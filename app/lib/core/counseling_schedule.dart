/// Generates future 60-minute appointment starts using WIB (UTC+7).
List<String> counselingSlots(DateTime instant,{
  Set<int> days=const {1,2,3,4,5,6,7},
  int startHour=8,
  int endHour=21,
  Set<String> reserved=const {},
}){
  final now=instant.toUtc().add(const Duration(hours:7));
  String two(int n)=>n.toString().padLeft(2,'0');
  final slots=<String>[];
  for(int offset=0;offset<14;offset++){
    final day=DateTime.utc(now.year,now.month,now.day+offset);
    if(!days.contains(day.weekday))continue;
    for(int hour=startHour;hour<endHour;hour++){
      final start=day.add(Duration(hours:hour));
      if(!start.isAfter(now))continue;
      final label='${two(day.day)}/${two(day.month)}/${day.year} • ${two(hour)}.00';
      if(!reserved.contains(label))slots.add(label);
    }
  }
  return slots;
}
