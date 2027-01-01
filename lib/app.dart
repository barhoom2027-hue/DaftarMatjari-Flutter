import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'core/theme/app_theme.dart';
import 'data/local_database.dart';

class DaftarMatjariApp extends StatelessWidget {
  const DaftarMatjariApp({super.key});
  @override Widget build(BuildContext context)=>MaterialApp(title:'دفتر متجري',debugShowCheckedModeBanner:false,theme:AppTheme.light,locale:const Locale('ar'),supportedLocales:const [Locale('ar'),Locale('en')],localizationsDelegates:const [GlobalMaterialLocalizations.delegate,GlobalWidgetsLocalizations.delegate,GlobalCupertinoLocalizations.delegate],home:const HomeScreen());
}
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int index=0,revision=0;
  void refresh()=>setState(()=>revision++);
  @override Widget build(BuildContext context){
    final pages=<Widget>[
      DashboardScreen(key:ValueKey('d$revision'),open:(v)=>setState(()=>index=v)),
      ModuleScreen(key:ValueKey('c$revision'),kind:ModuleKind.contacts,onChanged:refresh),
      ModuleScreen(key:ValueKey('p$revision'),kind:ModuleKind.products,onChanged:refresh),
      ModuleScreen(key:ValueKey('e$revision'),kind:ModuleKind.entries,onChanged:refresh),
      const SettingsScreen(),
    ];
    return Directionality(textDirection:ui.TextDirection.rtl,child:Scaffold(body:SafeArea(child:IndexedStack(index:index,children:pages)),bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(v)=>setState(()=>index=v),destinations:const [
      NavigationDestination(icon:Icon(Icons.dashboard_outlined),selectedIcon:Icon(Icons.dashboard),label:'الرئيسية'),
      NavigationDestination(icon:Icon(Icons.people_outline),selectedIcon:Icon(Icons.people),label:'الأطراف'),
      NavigationDestination(icon:Icon(Icons.inventory_2_outlined),selectedIcon:Icon(Icons.inventory_2),label:'المخزون'),
      NavigationDestination(icon:Icon(Icons.receipt_long_outlined),selectedIcon:Icon(Icons.receipt_long),label:'العمليات'),
      NavigationDestination(icon:Icon(Icons.settings_outlined),selectedIcon:Icon(Icons.settings),label:'الإعدادات'),
    ])));
  }
}
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key,required this.open});
  final ValueChanged<int> open;
  @override Widget build(BuildContext context)=>FutureBuilder<Map<String,double>>(future:LocalDatabase.instance.summary(),builder:(context,snapshot){
    final d=snapshot.data??{}; final fmt=NumberFormat('#,##0.##','en');
    return ListView(padding:const EdgeInsets.all(18),children:[
      Row(children:[Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:AppTheme.emerald,borderRadius:BorderRadius.circular(16)),child:const Icon(Icons.storefront,color:Colors.white,size:28)),const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('دفتر متجري',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),Text('إدارة متجرك من مكان واحد',style:TextStyle(color:Colors.black54))])),IconButton(onPressed:()=>open(4),icon:const Icon(Icons.settings_outlined))]),
      const SizedBox(height:22),
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF0F5B4C),Color(0xFF1C806A)]),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('حركة الحسابات المسجلة',style:TextStyle(color:Colors.white70)),const SizedBox(height:14),Row(children:[Expanded(child:_Money(label:'إجمالي المبيعات',value:fmt.format(d['sales']??0))),Container(width:1,height:44,color:Colors.white30),Expanded(child:_Money(label:'إجمالي المشتريات',value:fmt.format(d['purchases']??0)))]),const SizedBox(height:10),const Text('بالريال اليمني · السجلات بالعملات الأخرى تبقى بعملتها الأصلية',style:TextStyle(color:Colors.white70,fontSize:11))])),
      const SizedBox(height:20),const Text('ملخص المتجر',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:10),
      GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,mainAxisSpacing:10,crossAxisSpacing:10,childAspectRatio:1.55,children:[
        _Stat('العملاء',(d['customers']??0).toInt().toString(),Icons.people,AppTheme.emerald),_Stat('الموردون',(d['suppliers']??0).toInt().toString(),Icons.local_shipping,Colors.blueGrey),_Stat('الأصناف',(d['products']??0).toInt().toString(),Icons.inventory_2,Colors.deepOrange),_Stat('المبيعات',fmt.format(d['sales']??0),Icons.trending_up,Colors.green)]),
      const SizedBox(height:20),const Text('اختصارات سريعة',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),_Action('إضافة عميل أو مورد',Icons.person_add_alt_1,()=>open(1)),_Action('إضافة صنف للمخزون',Icons.add_box_outlined,()=>open(2)),_Action('تسجيل عملية مالية',Icons.post_add,()=>open(3)),
      const Padding(padding:EdgeInsets.only(top:12),child:Text('تُحفظ البيانات محلياً على الجهاز، ولا يحتاج التسجيل الأساسي إلى اتصال بالإنترنت.',style:TextStyle(color:Colors.black54))),
    ]);
  });
}
class _Money extends StatelessWidget {
  const _Money({required this.label,required this.value}); final String label,value;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(horizontal:8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:Colors.white70,fontSize:12)),const SizedBox(height:5),Text(value,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:20))]));
}
class _Stat extends StatelessWidget {
  const _Stat(this.label,this.value,this.icon,this.color); final String label,value; final IconData icon; final Color color;
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Icon(icon,color:color),Text(value,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:22)),Text(label,style:const TextStyle(color:Colors.black54))])));
}
class _Action extends StatelessWidget {
  const _Action(this.label,this.icon,this.tap); final String label; final IconData icon; final VoidCallback tap;
  @override Widget build(BuildContext context)=>Card(margin:const EdgeInsets.only(top:8),child:ListTile(leading:Icon(icon,color:AppTheme.emerald),title:Text(label),trailing:const Icon(Icons.chevron_left),onTap:tap));
}
enum ModuleKind {contacts,products,entries}
class ModuleScreen extends StatefulWidget {
  const ModuleScreen({super.key,required this.kind,required this.onChanged}); final ModuleKind kind; final VoidCallback onChanged;
  @override State<ModuleScreen> createState()=>_ModuleScreenState();
}
class _ModuleScreenState extends State<ModuleScreen> {
  bool suppliers=false;
  String get table=>widget.kind==ModuleKind.contacts?(suppliers?'suppliers':'customers'):widget.kind==ModuleKind.products?'products':'entries';
  String get title=>widget.kind==ModuleKind.contacts?'العملاء والموردون':widget.kind==ModuleKind.products?'المخزون والأصناف':'العمليات المالية';
  Future<void> add() async {if(widget.kind==ModuleKind.contacts){await addContact();}else if(widget.kind==ModuleKind.products){await addProduct();}else{await addEntry();}}
  Future<void> addContact() async {
    final name=TextEditingController(),phone=TextEditingController(),note=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(suppliers?'إضافة مورد':'إضافة عميل'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,autofocus:true,decoration:const InputDecoration(labelText:'الاسم *')),TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'رقم الهاتف')),TextField(controller:note,decoration:const InputDecoration(labelText:'ملاحظات'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('حفظ'))]));
    if(ok==true&&name.text.trim().isNotEmpty){await LocalDatabase.instance.addContact(table,name.text,phone.text,note.text);widget.onChanged();} name.dispose();phone.dispose();note.dispose();
  }
  Future<void> addProduct() async {
    final name=TextEditingController(),sku=TextEditingController(),qty=TextEditingController(text:'0'),cost=TextEditingController(text:'0'),sale=TextEditingController(text:'0');
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('إضافة صنف'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'اسم الصنف *')),TextField(controller:sku,decoration:const InputDecoration(labelText:'رمز الصنف')),TextField(controller:qty,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'الكمية')),TextField(controller:cost,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'سعر التكلفة')),TextField(controller:sale,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'سعر البيع'))])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('حفظ'))]));
    if(ok==true&&name.text.trim().isNotEmpty){await LocalDatabase.instance.addProduct(name.text,sku.text,double.tryParse(qty.text)??0,double.tryParse(cost.text)??0,double.tryParse(sale.text)??0);widget.onChanged();} name.dispose();sku.dispose();qty.dispose();cost.dispose();sale.dispose();
  }
  Future<void> addEntry() async {
    final party=TextEditingController(),amount=TextEditingController(),note=TextEditingController(); String type='sale',currency='YER';
    final ok=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,setD)=>AlertDialog(title:const Text('تسجيل عملية مالية'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      DropdownButtonFormField<String>(value:type,decoration:const InputDecoration(labelText:'نوع العملية'),items:const [DropdownMenuItem(value:'sale',child:Text('مبيعات')),DropdownMenuItem(value:'purchase',child:Text('مشتريات')),DropdownMenuItem(value:'receipt',child:Text('قبض')),DropdownMenuItem(value:'payment',child:Text('دفع'))],onChanged:(v)=>setD(()=>type=v??'sale')),
      TextField(controller:party,decoration:const InputDecoration(labelText:'اسم العميل أو المورد')),TextField(controller:amount,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'المبلغ *')),
      DropdownButtonFormField<String>(value:currency,decoration:const InputDecoration(labelText:'العملة'),items:const [DropdownMenuItem(value:'YER',child:Text('ريال يمني')),DropdownMenuItem(value:'SAR',child:Text('ريال سعودي')),DropdownMenuItem(value:'USD',child:Text('دولار أمريكي')),DropdownMenuItem(value:'EUR',child:Text('يورو'))],onChanged:(v)=>setD(()=>currency=v??'YER')),TextField(controller:note,decoration:const InputDecoration(labelText:'البيان أو الملاحظات'))])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('حفظ العملية'))])));
    final value=double.tryParse(amount.text);
    if(ok==true&&value!=null&&value>0){await LocalDatabase.instance.addEntry(type,party.text,value,currency,note.text);widget.onChanged();}else if(ok==true&&mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('أدخل مبلغاً صحيحاً أكبر من صفر')));} party.dispose();amount.dispose();note.dispose();
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(title),actions:[IconButton(onPressed:add,icon:const Icon(Icons.add_circle_outline))]),body:Column(children:[
    if(widget.kind==ModuleKind.contacts)Padding(padding:const EdgeInsets.fromLTRB(16,0,16,10),child:SegmentedButton<bool>(segments:const [ButtonSegment(value:false,label:Text('العملاء')),ButtonSegment(value:true,label:Text('الموردون'))],selected:{suppliers},onSelectionChanged:(v)=>setState(()=>suppliers=v.first))),
    Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:LocalDatabase.instance.rows(table),builder:(context,s){
      if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator()); final rows=s.data??[];
      if(rows.isEmpty)return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.inbox_outlined,size:54,color:Colors.black38),const SizedBox(height:12),const Text('لا توجد سجلات بعد'),const SizedBox(height:12),FilledButton.icon(onPressed:add,icon:const Icon(Icons.add),label:const Text('إضافة سجل'))]));
      return ListView.separated(padding:const EdgeInsets.all(14),itemCount:rows.length,separatorBuilder:(_,__)=>const SizedBox(height:7),itemBuilder:(c,i){
        final r=rows[i],id=r['id'] as int;
        if(widget.kind==ModuleKind.products)return Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.inventory_2)),title:Text(r['name'].toString()),subtitle:Text('الكمية: '+r['quantity'].toString()+' · التكلفة: '+r['cost_price'].toString()+' · البيع: '+r['sale_price'].toString()),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>remove(id))));
        if(widget.kind==ModuleKind.entries){const labels={'sale':'مبيعات','purchase':'مشتريات','receipt':'قبض','payment':'دفع'};final date=DateTime.tryParse(r['created_at'].toString());return Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.receipt_long)),title:Text((labels[r['type']]??'عملية')!+' · '+r['amount'].toString()+' '+r['currency'].toString()),subtitle:Text(r['party'].toString()+' · '+r['note'].toString()+'\n'+(date==null?'':DateFormat('yyyy/MM/dd HH:mm').format(date))),isThreeLine:true,trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>remove(id))));}
        return Card(child:ListTile(leading:CircleAvatar(child:Icon(suppliers?Icons.local_shipping:Icons.person_outline)),title:Text(r['name'].toString()),subtitle:Text(r['phone'].toString()+'\n'+r['note'].toString()),isThreeLine:true,trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>remove(id))));
      });
    })),
  ]),floatingActionButton:FloatingActionButton.extended(onPressed:add,icon:const Icon(Icons.add),label:const Text('إضافة')));
  Future<void> remove(int id) async {
    final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('تأكيد الحذف'),content:const Text('هل تريد حذف هذا السجل؟'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),FilledButton.tonal(onPressed:()=>Navigator.pop(c,true),child:const Text('حذف'))]));
    if(yes==true){await LocalDatabase.instance.deleteRow(table,id);widget.onChanged();}
  }
}
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('الإعدادات')),body:ListView(padding:const EdgeInsets.all(16),children:[
    const Card(child:ListTile(leading:Icon(Icons.storage,color:AppTheme.emerald),title:Text('قاعدة بيانات محلية'),subtitle:Text('تُحفظ بيانات المتجر على هذا الجهاز باستخدام SQLite.'))),
    const Card(child:ListTile(leading:Icon(Icons.currency_exchange,color:AppTheme.emerald),title:Text('العملات المدعومة'),subtitle:Text('YER ريال يمني · SAR ريال سعودي · USD دولار · EUR يورو'))),
    Card(child:ListTile(leading:const Icon(Icons.price_change_outlined,color:AppTheme.emerald),title:const Text('إضافة سعر صرف يدوي'),subtitle:const Text('حفظ سعر تحويل جديد مع الاحتفاظ بسجل الأسعار السابقة.'),onTap:()=>addRate(context))),
    const Card(child:ListTile(leading:Icon(Icons.shield_outlined,color:AppTheme.emerald),title:Text('الخصوصية'),subtitle:Text('لا يتطلب التسجيل الأساسي حساباً أو اتصالاً بالإنترنت.'))),
    const SizedBox(height:14),const Center(child:Text('دفتر متجري · الإصدار 0.2.0',style:TextStyle(color:Colors.black54))),
  ]));
  Future<void> addRate(BuildContext context) async {
    final ctrl=TextEditingController();String from='USD',to='YER';
    final ok=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,setD)=>AlertDialog(title:const Text('إضافة سعر صرف'),content:Column(mainAxisSize:MainAxisSize.min,children:[
      DropdownButtonFormField<String>(value:from,decoration:const InputDecoration(labelText:'من العملة'),items:const [DropdownMenuItem(value:'USD',child:Text('USD دولار')),DropdownMenuItem(value:'SAR',child:Text('SAR سعودي')),DropdownMenuItem(value:'EUR',child:Text('EUR يورو')),DropdownMenuItem(value:'YER',child:Text('YER يمني'))],onChanged:(v)=>setD(()=>from=v??from)),
      DropdownButtonFormField<String>(value:to,decoration:const InputDecoration(labelText:'إلى العملة'),items:const [DropdownMenuItem(value:'YER',child:Text('YER يمني')),DropdownMenuItem(value:'USD',child:Text('USD دولار')),DropdownMenuItem(value:'SAR',child:Text('SAR سعودي')),DropdownMenuItem(value:'EUR',child:Text('EUR يورو'))],onChanged:(v)=>setD(()=>to=v??to)),
      TextField(controller:ctrl,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'سعر التحويل')),
    ]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('حفظ'))])));
    final rate=double.tryParse(ctrl.text);
    if(ok==true&&rate!=null&&rate>0&&from!=to){await LocalDatabase.instance.addRate(from,to,rate);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ سعر الصرف')));}else if(ok==true&&context.mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تحقق من العملات والسعر')));}ctrl.dispose();
  }
}
