import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/widgets/list_state_view.dart';
import '../trips/trips_model.dart';
import 'catalogue_model.dart';
import 'country_tile.dart';
class CatalogueScreen extends StatefulWidget {
 const CatalogueScreen({super.key});
 @override State<CatalogueScreen> createState()=>_CatalogueScreenState();
}
class _CatalogueScreenState extends State<CatalogueScreen>{
 late final search=TextEditingController(text:context.read<CatalogueModel>().query);
 @override void dispose(){search.dispose();super.dispose();}
 @override Widget build(BuildContext context){
  final m=context.watch<CatalogueModel>();
  return Scaffold(appBar:AppBar(title:const Text('Trip Atlas'),actions:[
   IconButton(tooltip:'My trips',icon:const TripBadge(),onPressed:()=>Navigator.pushNamed(context,Routes.trips)),
   IconButton(tooltip:'Settings',icon:const Icon(Icons.settings),onPressed:()=>Navigator.pushNamed(context,Routes.settings)),
  ]),body:Column(children:[
   Padding(padding:const EdgeInsets.all(12),child:TextField(controller:search,textInputAction:TextInputAction.search,onSubmitted:m.load,decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'Search countries'))),
   if(m.stale)MaterialBanner(content:const Text('Saved countries · offline'),actions:[TextButton(onPressed:m.load,child:const Text('Refresh'))]),
   Expanded(child:ListStateView(loading:m.loading,error:m.error,empty:m.items.isEmpty,emptyLabel:'No countries match this search.',emptyAction:'Show all countries',onEmpty:(){search.clear();m.load('');},retry:m.load,
    child:RefreshIndicator(onRefresh:m.load,child:LayoutBuilder(builder:(_,size){
     if(size.maxWidth>=600)return GridView.builder(physics:const AlwaysScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent:380,mainAxisExtent:80),itemCount:m.items.length,itemBuilder:(_,i)=>CountryTile(m.items[i]));
     return ListView.separated(physics:const AlwaysScrollableScrollPhysics(),itemCount:m.items.length,separatorBuilder:(_,_)=>const Divider(height:1),itemBuilder:(_,i)=>CountryTile(m.items[i]));
    })))),
  ]));
 }
}
class TripBadge extends StatelessWidget {
 const TripBadge({super.key});
 @override Widget build(BuildContext context){
  // Only changes to the number of trips rebuild this badge.
  final count=context.select<TripsModel,int>((model)=>model.items.length);
  return Badge.count(count:count,isLabelVisible:count>0,child:const Icon(Icons.bookmark_border));
 }
}
