export interface Env { GROQ_API_KEY: string }
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Methods":"POST, OPTIONS","Access-Control-Allow-Headers":"Content-Type"};
const schema={type:"object",additionalProperties:false,properties:{operation_type:{type:"string",enum:["sale","purchase","receipt","payment"]},party:{type:"string"},amount:{type:["number","null"]},currency:{type:"string",enum:["YER","SAR","USD","EUR"]},summary:{type:"string"},confidence:{type:"number"},needs_review:{type:"boolean"}},required:["operation_type","party","amount","currency","summary","confidence","needs_review"]};
export default {async fetch(request:Request,env:Env):Promise<Response>{
 if(request.method==="OPTIONS")return new Response(null,{headers:cors});
 if(request.method!=="POST")return Response.json({error:"Method not allowed"},{status:405,headers:cors});
 if(!env.GROQ_API_KEY)return Response.json({error:"AI service is not configured"},{status:503,headers:cors});
 try{
  const body=await request.json() as {text?:string};const text=(body.text||"").trim();
  if(!text||text.length>6000)return Response.json({error:"Text is required and must be at most 6000 characters"},{status:400,headers:cors});
  const upstream=await fetch("https://api.groq.com/openai/v1/chat/completions",{method:"POST",headers:{Authorization:"Bearer "+env.GROQ_API_KEY,"Content-Type":"application/json"},body:JSON.stringify({model:"openai/gpt-oss-20b",temperature:0,response_format:{type:"json_schema",json_schema:{name:"store_transaction",strict:true,schema}},messages:[{role:"system",content:"أنت محلل محاسبي لمتجر في اليمن. افهم النص العربي واللهجة اليمنية واستخرج عملية واحدة فقط. sale تعني بيع، purchase شراء، receipt قبض، payment دفع. لا تخترع مبلغاً؛ استخدم null إذا لم يذكر. العملة الافتراضية YER ما لم تذكر عملة أخرى. إذا كان الوصف غامضاً اجعل needs_review true وخفّض confidence. أعد JSON فقط."},{role:"user",content:text}]})});
  const payload=await upstream.json() as any;if(!upstream.ok)return Response.json({error:"AI provider error",details:payload?.error?.message||"upstream failure"},{status:502,headers:cors});
  const content=payload?.choices?.[0]?.message?.content;if(typeof content!=="string")throw new Error("Empty AI response");
  return new Response(content,{status:200,headers:{...cors,"Content-Type":"application/json; charset=utf-8","Cache-Control":"no-store"}});
 }catch(error){return Response.json({error:error instanceof Error?error.message:"Unexpected error"},{status:500,headers:cors});}
}};