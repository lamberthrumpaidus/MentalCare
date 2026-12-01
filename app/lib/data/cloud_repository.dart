part of 'repository.dart';

/// Online implementation. LocalRepository is retained only for the existing
/// academic offline build. Online mode never falls back to local authentication.
class CloudRepository extends LocalRepository {
  CloudRepository._() : super._();
  static final instance = CloudRepository._();
  SupabaseClient get client => Supabase.instance.client;
  String get _uid => client.auth.currentUser?.id ?? (throw StateError('Masuk kembali.'));
  String get _email => client.auth.currentUser?.email ?? '';

  @override
  Future<void> init() async {}
  @override
  Future<void> close() async {}

  Future<Map<String, Object?>?> account() async {
    if (client.auth.currentSession == null) return null;
    final user = (await client.auth.getUser()).user;
    if (user == null || user.emailConfirmedAt == null) return null;
    final admin = await client.rpc('mc_is_admin') == true;
    final profile = await client.from('profiles').select('full_name,email').eq('id',user.id).maybeSingle();
    if (profile == null) return null;
    return {'name':profile['full_name'], 'email':user.email, 'role':admin?'admin':'user'};
  }

  Future<Map<String,Object?>?> signInCloud(String role,String email,String password) async {
    await client.auth.signInWithPassword(email:email,password:password);
    final accountData = await account();
    if (accountData == null || accountData['role'] != role ||
      (role=='user' && EmailValidation.reserved(email))) {
      await signOutCloud();
      return null;
    }
    return accountData;
  }
  Future<void> signOutCloud() => client.auth.signOut(scope: SignOutScope.local);

  Future<void> resendVerification(String email) => client.auth.resend(
    type: OtpType.signup,
    email: EmailValidation.normalize(email),
    emailRedirectTo: CloudConfig.emailRedirect.isEmpty ? null : CloudConfig.emailRedirect,
  );

  Future<void> requestPasswordReset(String email) => client.auth.resetPasswordForEmail(
    EmailValidation.normalize(email),
    redirectTo: CloudConfig.emailRedirect.isEmpty ? null : CloudConfig.emailRedirect,
  );

  Future<void> updatePassword(String newPassword) =>
    client.auth.updateUser(UserAttributes(password: newPassword));

  @override
  Future<void> registerUser(String fullName,String email,String password) async {
    if (!EmailValidation.allowedRegistration(email) || fullName.trim().length<3 ||
      fullName.trim().length>80 || password.length<8 || password.length>128) {
      throw ArgumentError('Data akun tidak valid.');
    }
    final response = await client.auth.signUp(
      email:EmailValidation.normalize(email),password:password,
      data:{'full_name':fullName.trim()},
      emailRedirectTo:CloudConfig.emailRedirect.isEmpty?null:CloudConfig.emailRedirect,
    );
    // Never allow the form to grant a role or bypass verification.
    if (response.session != null) await signOutCloud();
  }

  @override
  Future<Map<String,Object?>?> authenticateUser(String email,String password) =>
    signInCloud('user',email,password);

  List<Map<String,Object?>> _rows(dynamic data) =>
    (data as List).map((r)=>Map<String,Object?>.from(r as Map)).toList();

  void _own(String email) {
    if(EmailValidation.normalize(email)!=EmailValidation.normalize(_email)) {
      throw StateError('Akun tidak sesuai.');
    }
  }
  Future<String?> _idForEmail(String email) async {
    if(EmailValidation.normalize(email)==EmailValidation.normalize(_email)) return _uid;
    final row=await client.from('profiles').select('id').eq('email',EmailValidation.normalize(email)).maybeSingle();
    return row?['id'] as String?;
  }

  @override
  Future<List<Map<String,Object?>>> users() async =>
    _rows(await client.from('profiles').select('id,full_name,email,created_at').order('created_at',ascending:false));

  @override
  Future<void> updateUserName(String email,String name) async {
    _own(email);
    await client.from('profiles').update({'full_name':name.trim()}).eq('id',_uid).select('id').single();
  }
  @override
  Future<List<Map<String,Object?>>> moods(String email) async {
    _own(email);
    return _rows(await client.from('moods').select().eq('user_id',_uid).order('id',ascending:false));
  }
  @override
  Future<void> saveMood(String email,String label) async {
    _own(email);
    await client.from('moods').insert({'user_id':_uid,'label':label});
  }
  @override
  Future<void> updateMood(String email,int id,String label) async {
    _own(email);
    await client.from('moods').update({'label':label}).eq('id',id).eq('user_id',_uid).select('id').single();
  }
  @override
  Future<void> deleteMood(String email,int id) async {
    _own(email);
    await client.from('moods').delete().eq('id',id).eq('user_id',_uid).select('id').single();
  }
  @override
  Future<List<Map<String,Object?>>> journals(String email) async {
    _own(email);
    return _rows(await client.from('journals').select().eq('user_id',_uid).order('id',ascending:false));
  }
  @override
  Future<void> saveJournal(String email,String title,String body,{int? id}) async {
    _own(email);
    if(id==null) {
      await client.from('journals').insert({'user_id':_uid,'title':title,'body':body});
    } else {
      await client.from('journals').update({'title':title,'body':body}).eq('id',id).eq('user_id',_uid);
    }
  }
  @override
  Future<void> deleteJournal(String email,int id) async {
    _own(email);
    await client.from('journals').delete().eq('id',id).eq('user_id',_uid);
  }
  @override
  Future<List<Map<String,Object?>>> counselors({bool includeInactive=false}) async =>
    _rows(await (includeInactive?client.from('counselors').select():client.from('counselors').select().eq('active',true)).order('id'));
  @override
  Future<void> saveCounselor(String name,String specialty,String bio,int price,{int? id,bool active=true,List<int> availableDays=const [1,2,3,4,5,6,7],int startHour=8,int endHour=21,bool onlineEnabled=true,bool inPersonEnabled=true}) async {
    final data={'name':name,'specialty':specialty,'bio':bio,'price':price,'active':active,'available_days':availableDays,'start_hour':startHour,'end_hour':endHour,'online_enabled':onlineEnabled,'in_person_enabled':inPersonEnabled};
    if(id==null) {await client.from('counselors').insert(data);}
    else {await client.from('counselors').update(data).eq('id',id);}
  }
  @override
  Future<void> deleteCounselor(int id) async {
    await client.from('counselors').update({'active':false}).eq('id',id);
  }
  @override
  Future<List<Map<String,Object?>>> seminars() async =>
    _rows(await client.from('seminars').select().eq('active',true).order('id'));
  @override
  Future<void> saveSeminar(String title,String summary,String schedule,int price,{int? id}) async {
    final data={'title':title,'summary':summary,'schedule':schedule,'price':price};
    if(id==null) {await client.from('seminars').insert(data);}
    else {await client.from('seminars').update(data).eq('id',id);}
  }
  @override
  Future<void> deleteSeminar(int id) async {
    await client.from('seminars').update({'active':false}).eq('id',id);
  }
  @override
  Future<List<Map<String,Object?>>> seminarSignups(String email) async {
    _own(email);
    final rows=_rows(await client.from('seminar_signups').select().eq('user_id',_uid).order('id',ascending:false));
    return rows.map((r)=>{...r,'email':_email}).toList();
  }
  @override
  Future<bool> registerSeminar(String email,Map<String,Object?> seminar) async {
    _own(email);
    return await client.rpc('mc_register_seminar',params:{'p_seminar_id':seminar['id']})==true;
  }

  Future<List<Map<String,Object?>>> _withEmails(List<Map<String,Object?>> rows) async {
    if(rows.isEmpty)return rows;
    final ids=rows.map((r)=>r['user_id'].toString()).toSet().toList();
    final profiles=_rows(await client.from('profiles').select('id,email').inFilter('id',ids));
    final emails={for(final p in profiles)p['id']:p['email']};
    return rows.map((r)=>{...r,'email':emails[r['user_id']]??''}).toList();
  }
  @override
  Future<List<Map<String,Object?>>> bookings({String? email}) async {
    var q=client.from('bookings').select();
    if(email!=null){
      final id=await _idForEmail(email);
      if(id==null)return [];
      q=q.eq('user_id',id);
    }
    return _withEmails(_rows(await q.order('id',ascending:false)));
  }
  @override
  Future<int> createBooking(String email,Map<String,Object?> counselor,String schedule,{String method='Transfer Bank'}) async {
    _own(email);
    final result=await client.rpc('mc_create_booking',params:{
      'p_counselor_id':counselor['id'],'p_schedule':schedule,'p_method':method});
    return (result as num).toInt();
  }
  @override
  Future<Map<String,Object?>?> booking(int id,{String? email}) async {
    var q=client.from('bookings').select().eq('id',id);
    if(email!=null){
      final uid=await _idForEmail(email);
      if(uid==null)return null;
      q=q.eq('user_id',uid);
    }
    final row=await q.maybeSingle();
    if(row==null)return null;
    return (await _withEmails([Map<String,Object?>.from(row)])).first;
  }

  @override
  Future<void> uploadProof(int bookingId,String email,String photoPath) async {
    _own(email);
    final bytes=photoPath.startsWith('data:image/')
      ? base64Decode(photoPath.substring(photoPath.indexOf(',')+1))
      : await XFile(photoPath).readAsBytes();
    if(bytes.isEmpty||bytes.length>5*1024*1024)throw StateError('Ukuran foto maksimal 5 MB.');
    final png=bytes.length>=8 && bytes[0]==137 && bytes[1]==80 && bytes[2]==78 && bytes[3]==71;
    final jpeg=bytes.length>=3 && bytes[0]==255 && bytes[1]==216 && bytes[2]==255;
    final webp=bytes.length>=12 && String.fromCharCodes(bytes.sublist(0,4))=='RIFF' &&
      String.fromCharCodes(bytes.sublist(8,12))=='WEBP';
    if(!png&&!jpeg&&!webp)throw StateError('Gunakan JPG, PNG, atau WebP.');
    final ext=png?'png':webp?'webp':'jpg';
    final mime=png?'image/png':webp?'image/webp':'image/jpeg';
    final random=Random.secure();
    final nonce=List.generate(16,(_)=>random.nextInt(256).toRadixString(16).padLeft(2,'0')).join();
    final path='$_uid/$bookingId/$nonce.$ext';
    await client.storage.from('mentalcare-proofs').uploadBinary(path,bytes,
      fileOptions:FileOptions(contentType:mime,upsert:false));
    await client.rpc('mc_submit_proof',params:{'p_booking_id':bookingId,'p_path':path});
  }
  @override
  Future<void> reviewBooking(int bookingId,String newStatus) async {
    await client.rpc('mc_review_booking',params:{'p_booking_id':bookingId,'p_status':newStatus});
  }
  @override
  Future<List<Map<String,Object?>>> stories() async =>
    _rows(await client.rpc('mc_stories_feed'));
  @override
  Future<void> saveStory(String email,String body) async {
    _own(email);
    await client.from('stories').insert({'user_id':_uid,'body':body});
  }
}
