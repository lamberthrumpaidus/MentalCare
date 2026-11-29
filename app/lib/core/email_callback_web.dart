// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

Map<String,String> readEmailCallback(){
  final uri=Uri.base;
  final action=uri.queryParameters['mc_action'];
  if(action!='verify' && action!='recovery')return const {};
  String? token;
  try{token=Uri.splitQueryString(uri.fragment)['token_hash'];}catch(_){}
  // The secret travels in the URL fragment, not in HTTP request logs.
  // Remove it from browser history before initializing the auth SDK.
  html.window.history.replaceState(null,'MentalCare',uri.path);
  return {'action':action!,'token':token??''};
}
