import '../../core/api/api_exception.dart';
import '../../core/api/json_fields.dart';
class Trip {
 const Trip({this.id,required this.country,required this.date,required this.status,required this.budget,required this.notes,required this.rating});
 final String? id;
 final String country,status,notes;
 final DateTime date;
 final double budget;
 final int rating;
 bool get visited=>status=='Visited';
 factory Trip.fromJson(Json j){
  final date=DateTime.tryParse(field(j,'date','trip'));
  if(date==null)throw const BadResponseException('trip: invalid date');
  return Trip(id:field<String?>(j,'id','trip'),country:field(j,'country','trip'),date:date,status:field(j,'status','trip'),
  budget:field<num>(j,'budget','trip').toDouble(),notes:field(j,'notes','trip'),rating:field<num>(j,'rating','trip').toInt());
 }
 Json toJson()=>{if(id!=null)'id':id,'country':country,'date':date.toIso8601String(),'status':status,'budget':budget,'notes':notes,'rating':rating};
 Trip copyWith({String? id,String? country,DateTime? date,String? status,double? budget,String? notes,int? rating})=>Trip(id:id??this.id,country:country??this.country,date:date??this.date,status:status??this.status,budget:budget??this.budget,notes:notes??this.notes,rating:rating??this.rating);
}
