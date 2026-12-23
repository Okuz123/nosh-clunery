import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS"};
const reply=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...cors,"Content-Type":"application/json"}});
function maskedIp(req:Request){const raw=(req.headers.get("cf-connecting-ip")||req.headers.get("x-forwarded-for")||"").split(",")[0].trim();if(!raw)return "Unavailable";const chars=raw.split("");let n=0;for(let i=chars.length-1;i>=0&&n<4;i--)if(/[0-9]/.test(chars[i])){chars[i]="*";n++;}return chars.join("");}
function deviceInfo(ua:string){const u=ua.toLowerCase();return {device_label:/ipad|tablet/.test(u)?"Tablet":/mobi|iphone|android/.test(u)?"Mobile":"Desktop",browser_label:/edg\//.test(u)?"Edge":/firefox\//.test(u)?"Firefox":/chrome\//.test(u)?"Chrome":/safari\//.test(u)?"Safari":"Other"};}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});if(req.method!=="POST")return reply({error:"Method not allowed"},405);
 const url=Deno.env.get("SUPABASE_URL")!,serviceKey=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,anonKey=Deno.env.get("SUPABASE_ANON_KEY")!,token=(req.headers.get("Authorization")||"").replace(/^Bearer\s+/i,"");
 if(!token)return reply({error:"Sign in required."},401);
 const admin=createClient(url,serviceKey,{auth:{persistSession:false}}),{data:{user},error:authError}=await admin.auth.getUser(token);
 if(authError||!user)return reply({error:"Session invalid. Sign in again."},401);
 const {data:actor}=await admin.from("profiles").select("role").eq("id",user.id).maybeSingle(),role=actor?.role||"",body=await req.json().catch(()=>({})),action=body.action,device=deviceInfo(String(body.device_hint||req.headers.get("user-agent")||""));
 const recordActivity=async(actionName:string,entityType:string,entityId:string|null,details:Record<string,unknown>={})=>{await admin.from("admin_activity").insert({actor_id:user.id,action:actionName,entity_type:entityType,entity_id:entityId,details,ip_masked:maskedIp(req),...device});};
 if(action==="log_activity"){
  if(!["admin","staff","owner","superowner"].includes(role))return reply({error:"Staff access required."},403);
  const {error}=await admin.from("admin_activity").insert({actor_id:user.id,action:String(body.activity||"update").slice(0,80),entity_type:String(body.entity_type||"website").slice(0,80),entity_id:body.entity_id?String(body.entity_id).slice(0,120):null,details:body.details&&typeof body.details==="object"?body.details:{},ip_masked:maskedIp(req),...device});
  return error?reply({error:error.message},400):reply({message:"Activity recorded."});
 }
 if(action==="get_my_discount"){
  if(role!=="customer")return reply({discount:null});
  const {data,error}=await admin.from("customer_special_discounts").select("discount_percent,expires_at,note").eq("user_id",user.id).eq("active",true).maybeSingle();
  if(error)return reply({error:error.message},400);
  const valid=data&&(!data.expires_at||new Date(data.expires_at).getTime()>Date.now());
  return reply({discount:valid?data:null});
 }
 if(action==="record_customer_activity"){
  if(role!=="customer")return reply({error:"Customer account required."},403);
  const eventType=body.event_type==="login"?"login":body.event_type==="page_view"?"page_view":null;
  if(!eventType)return reply({error:"Unsupported activity event."},400);
  const pageLabel=String(body.page_label||"/").replace(/[^a-zA-Z0-9/_-]/g,"").slice(0,80)||"/";
  if(eventType==="page_view"){
   const {data:recent}=await admin.from("customer_interactions").select("id,created_at").eq("user_id",user.id).eq("event_type","page_view").eq("page_label",pageLabel).order("created_at",{ascending:false}).limit(1).maybeSingle();
   if(recent&&Date.now()-new Date(recent.created_at).getTime()<30000)return reply({message:"Recent page interaction already recorded."});
  }
  const {error}=await admin.from("customer_interactions").insert({user_id:user.id,event_type:eventType,page_label:pageLabel,ip_masked:maskedIp(req),...device});
  return error?reply({error:error.message},400):reply({message:"Customer activity recorded."});
 }
 if(action==="list_customers"){
  if(!["admin","owner","superowner"].includes(role))return reply({error:"Administrator access required."},403);
  const ownerView=["owner","superowner"].includes(role);
  const [profilesResult,ordersResult]=await Promise.all([
   admin.from("profiles").select("id,full_name,phone,address_line,locality,pincode,landmark,role,created_at,updated_at").eq("role","customer").order("created_at",{ascending:false}).limit(5000),
   admin.from("orders").select("id,user_id,order_number,status,total_amount,payment_status,created_at,updated_at,order_type,items").order("created_at",{ascending:false}).limit(10000)
  ]);
  if(profilesResult.error)return reply({error:profilesResult.error.message},400);
  if(ordersResult.error)return reply({error:ordersResult.error.message},400);
  const authUsers:any[]=[];
  for(let page=1;page<=20;page++){const {data,error}=await admin.auth.admin.listUsers({page,perPage:1000});if(error)return reply({error:error.message},400);const batch=data.users||[];authUsers.push(...batch);if(batch.length<1000)break;}
  const authMap=new Map(authUsers.map((u:any)=>[u.id,u]));
  const ordersByUser=new Map<string,any[]>();
  for(const order of ordersResult.data||[]){if(!order.user_id)continue;const list=ordersByUser.get(order.user_id)||[];list.push(order);ordersByUser.set(order.user_id,list);}
  let interactionMap=new Map<string,any[]>();
  if(ownerView){
   const {data:events,error}=await admin.from("customer_interactions").select("id,user_id,event_type,page_label,ip_masked,device_label,browser_label,created_at").order("created_at",{ascending:false}).limit(10000);
   if(error)return reply({error:error.message},400);
   for(const event of events||[]){const list=interactionMap.get(event.user_id)||[];if(list.length<20)list.push(event);interactionMap.set(event.user_id,list);}
  }
  const customers=(profilesResult.data||[]).map((p:any)=>{
   const auth=authMap.get(p.id),orders=ordersByUser.get(p.id)||[],counts:Record<string,number>={};
   for(const order of orders)counts[order.status]=(counts[order.status]||0)+1;
   const base={...p,email:auth?.email||"",orders_count:orders.length,order_status_counts:counts,order_history:orders.map((o:any)=>({id:o.id,order_number:o.order_number,status:o.status,total_amount:o.total_amount,payment_status:o.payment_status,created_at:o.created_at,updated_at:o.updated_at,order_type:o.order_type,items:o.items}))};
   if(!ownerView)return base;
   const events=interactionMap.get(p.id)||[],login=events.find((e:any)=>e.event_type==="login"),last=events[0];
   return {...base,last_login_at:auth?.last_sign_in_at||login?.created_at||null,last_login_ip_masked:login?.ip_masked||null,last_login_device:login?.device_label||null,last_login_browser:login?.browser_label||null,last_interaction_at:last?.created_at||null,last_interaction_page:last?.page_label||null,last_interaction_ip_masked:last?.ip_masked||null,interactions:events, special_discount:null};
  });
  if(ownerView){
   const {data:discounts,error}=await admin.from("customer_special_discounts").select("id,user_id,discount_percent,active,expires_at,note,updated_at").in("user_id",customers.map((c:any)=>c.id));
   if(error)return reply({error:error.message},400);
   const discountMap=new Map((discounts||[]).map((d:any)=>[d.user_id,d]));
   for(const customer of customers)customer.special_discount=discountMap.get(customer.id)||null;
  }
  return reply({customers,view:ownerView?"owner":"admin",limits:{profiles:5000,orders:10000,interactions:10000}});
 }
 if(!["owner","superowner"].includes(role))return reply({error:"Owner access required."},403);
 if(action==="set_customer_discount"){
  const id=String(body.user_id||"");
  const percent=Number(body.discount_percent);
  if(!id||!Number.isFinite(percent)||percent<0||percent>100)return reply({error:"Choose a customer and a discount from 0 to 100 percent."},400);
  const {data:target}=await admin.from("profiles").select("id,role").eq("id",id).maybeSingle();
  if(!target||target.role!=="customer")return reply({error:"Discounts can only be assigned to customer accounts."},404);
  if(percent===0){
   const {error}=await admin.from("customer_special_discounts").delete().eq("user_id",id);
   if(error)return reply({error:error.message},400);
  }else{
   const expires=body.expires_at?new Date(body.expires_at):null;
   if(expires&&Number.isNaN(expires.getTime()))return reply({error:"Invalid discount expiry date."},400);
   if(expires&&expires.getTime()<=Date.now())return reply({error:"Expiry must be in the future."},400);
   const {error}=await admin.from("customer_special_discounts").upsert({user_id:id,discount_percent:percent,active:true,expires_at:expires?expires.toISOString():null,note:String(body.note||"").trim().slice(0,300)||null,created_by:user.id,updated_at:new Date().toISOString()},{onConflict:"user_id"});
   if(error)return reply({error:error.message},400);
  }
  await recordActivity(percent===0?"remove_customer_discount":"set_customer_discount","customer",id,{discount_percent:percent});
  return reply({message:percent===0?"Special discount removed.":"Special customer discount saved. New orders will use it automatically."});
 }
 if(action==="send_customer_message"){
  const id=String(body.user_id||""),title=String(body.title||"").trim().slice(0,100),message=String(body.message||"").trim().slice(0,1500);
  if(!id||!title||!message)return reply({error:"Select a customer and enter a title and message."},400);
  const {data:target}=await admin.from("profiles").select("id,role").eq("id",id).maybeSingle();
  if(!target||target.role!=="customer")return reply({error:"Messages can only be sent to customer accounts."},404);
  const {error}=await admin.from("customer_notifications").insert({user_id:id,title,message,notification_type:"owner_message",entity_type:"owner_message",entity_id:null,is_read:false});
  if(error)return reply({error:error.message},400);
  await recordActivity("send_customer_message","customer",id,{title});
  return reply({message:"Notification sent to the customer's NOSH account."});
 }
 if(action==="list_team"){
  const p=await admin.from("profiles").select("id,full_name,phone,role,created_at").in("role",["admin","owner","superowner","staff"]).order("created_at",{ascending:false});if(p.error)return reply({error:p.error.message},400);
  const {data:users,error}=await admin.auth.admin.listUsers({page:1,perPage:1000});if(error)return reply({error:error.message},400);const map=new Map((users.users||[]).map((u:any)=>[u.id,u.email||""]));return reply({team:(p.data||[]).map((x:any)=>({...x,email:map.get(x.id)||""}))});
 }
 if(action==="invite_admin"){
  const email=String(body.email||"").trim().toLowerCase(),fullName=String(body.full_name||"").trim();if(!email||!fullName)return reply({error:"Full name and email are required."},400);
  const {data,error}=await admin.auth.admin.inviteUserByEmail(email,{data:{full_name:fullName},redirectTo:String(body.redirect_to||"")+"/reset-password"});if(error)return reply({error:error.message},400);
  if(data.user){const {error:e}=await admin.from("profiles").upsert({id:data.user.id,full_name:fullName,role:"admin"},{onConflict:"id"});if(e)return reply({error:"Invitation created but role setup failed: "+e.message},400);}
  await recordActivity("invite_admin","auth_user",data.user?.id||null,{email});return reply({message:"Secure administrator invitation sent. The invitee creates their own password by email."});
 }
 const id=String(body.user_id||"");if(!id)return reply({error:"Target account is required."},400);if(id===user.id)return reply({error:"You cannot change your own account here."},400);
 const {data:target}=await admin.from("profiles").select("id,role").eq("id",id).maybeSingle();if(!target)return reply({error:"Account not found."},404);
 if(action==="reset_password"){
  const {data:t}=await admin.auth.admin.getUserById(id);if(!t.user?.email)return reply({error:"This account has no email address."},400);
  const mailer=createClient(url,anonKey,{auth:{persistSession:false}}),{error}=await mailer.auth.resetPasswordForEmail(t.user.email,{redirectTo:String(body.redirect_to||new URL("/",req.url).origin)+"/reset-password"});if(error)return reply({error:error.message},400);
  await recordActivity("password_reset_email","auth_user",id,{email:t.user.email});return reply({message:"Password reset email requested. Delivery depends on Supabase Auth email/SMTP configuration."});
 }
 if(action==="delete_admin"){
  if(target.role!=="admin")return reply({error:"Only accounts with the admin role can be deleted here."},400);const {error}=await admin.auth.admin.deleteUser(id);if(error)return reply({error:error.message},400);await admin.from("profiles").delete().eq("id",id);await recordActivity("delete_admin","auth_user",id,{});return reply({message:"Admin account deleted."});
 }
 if(action==="promote_superowner"){
  if(target.role!=="owner")return reply({error:"Only an existing owner can be promoted to superowner."},400);const {error}=await admin.from("profiles").update({role:"superowner",updated_at:new Date().toISOString()}).eq("id",id);if(error)return reply({error:error.message},400);await recordActivity("promote_superowner","profile",id,{from:"owner",to:"superowner"});return reply({message:"Owner promoted to superowner."});
 }
 return reply({error:"Unknown action."},400);
});