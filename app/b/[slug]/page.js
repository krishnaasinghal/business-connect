import {db,validUrl} from '../../../lib/db';
import {notFound} from 'next/navigation';
import Landing from './view';
export const dynamic='force-dynamic';
async function load(slug){const {data,error}=await db().from('businesses').select('*,links(*)').eq('slug',slug).eq('published',true).maybeSingle();if(error)throw Error(error.message);return data}
export async function generateMetadata({params}){const {slug}=await params;const b=await load(slug);return {title:b?`${b.name} | Connect with us`:'Business not found',description:b?.description||'Connect with this business'}}
export default async function Page({params}){const {slug}=await params;const b=await load(slug);if(!b)notFound();return <Landing business={{...b,links:b.links.filter(l=>l.enabled&&validUrl(l.url)).sort((a,b)=>a.position-b.position)}}/>}
