import { createClient } from '@supabase/supabase-js';
export function db(){return createClient(process.env.NEXT_PUBLIC_SUPABASE_URL,process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY)}
export const types={review:'Google Reviews',maps:'Google Maps',instagram:'Instagram',whatsapp:'WhatsApp',website:'Website',menu:'Menu',custom:'Custom link'};
export function validUrl(value){try{return ['https:','http:'].includes(new URL(value).protocol)}catch{return false}}
