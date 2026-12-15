import {db} from '../../../lib/db';
export const dynamic='force-dynamic';
const headers={'Cache-Control':'no-store, no-cache, max-age=0, must-revalidate','Pragma':'no-cache','X-Robots-Tag':'noindex, nofollow','Content-Type':'text/plain; charset=utf-8'};
export async function GET(request,{params}){
 const {code}=await params;
 if(!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(code))return new Response('QR code not found.',{status:404,headers});
 const {data,error}=await db().rpc('resolve_dynamic_qr',{p_code:code});
 if(error)return new Response('Temporarily unavailable. Please try again.',{status:503,headers});
 if(!data)return new Response('This QR code is not active yet. Please check again later.',{status:404,headers});
 try{const url=new URL(data);if(!['https:','http:'].includes(url.protocol)||url.username||url.password)throw Error();return new Response(null,{status:302,headers:{...headers,Location:url.href}})}catch{return new Response('Destination unavailable.',{status:404,headers})}
}
