import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'reading_seed.dart';
import 'cloud_config.dart';

class ReadingRepository {
  ReadingRepository(this.email);
  final String email;
  SupabaseClient get client=>Supabase.instance.client;
  String get uid=>client.auth.currentUser?.id??(throw StateError('Session required'));
  String key(String kind)=>'mc_reading_'+kind+'_'+email;
  Future<List<Map<String,Object?>>> articles({bool admin=false}) async {
    if(!CloudConfig.enabled)return readingSeed;
    var q=client.from('reading_articles').select();
    if(!admin)q=q.eq('published',true);
    return List<Map<String,Object?>>.from(await q.order('id'));
  }
  Future<Map<int,Map<String,Object?>>> activity() async {
    if(CloudConfig.enabled){
      final rows=await client.from('reading_activity').select().eq('user_id',uid);
      return {for(final r in rows)(r['article_id'] as num).toInt():Map<String,Object?>.from(r)};
    }
    final p=SharedPreferencesAsync(), result=<int,Map<String,Object?>>{};
    for(final id in await p.getStringList(key('favorite'))??[]){final n=int.tryParse(id);if(n!=null)result[n]={'favorite':true};}
    for(final id in await p.getStringList(key('history'))??[]){final n=int.tryParse(id);if(n!=null)(result[n]??={})['last_read_at']='read';}
    return result;
  }
  Future<void> favorite(int id,bool value) async {
    if(CloudConfig.enabled){
      await client.from('reading_activity').upsert({'user_id':uid,'article_id':id,'favorite':value},onConflict:'user_id,article_id',defaultToNull:false);
      return;
    }
    final p=SharedPreferencesAsync(),k=key('favorite');
    final list=(await p.getStringList(k)??[]).toSet();
    if(value){list.add('$id');}else{list.remove('$id');}
    await p.setStringList(k,list.toList());
  }
  Future<void> markRead(int id) async {
    if(CloudConfig.enabled){
      await client.from('reading_activity').upsert({'user_id':uid,'article_id':id,'last_read_at':DateTime.now().toUtc().toIso8601String()},onConflict:'user_id,article_id',defaultToNull:false);
      return;
    }
    final p=SharedPreferencesAsync(),k=key('history');
    final list=(await p.getStringList(k)??[]).toSet()..add('$id');
    await p.setStringList(k,list.toList());
  }
  Future<void> save(Map<String,Object?> data,{int? id}) async {
    if(!CloudConfig.enabled)throw StateError('Online mode required');
    if(id==null){await client.from('reading_articles').insert(data);}
    else{await client.from('reading_articles').update(data).eq('id',id).select('id').single();}
  }
}
