// Create by LamberthRumpaidus
import 'dart:js_interop';
@JS('mentalCareInstall')
external JSString _requestInstall();
String requestMentalCareInstall(){
  try{return _requestInstall().toDart;}catch(_){return 'manual';}
}
