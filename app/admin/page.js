import Dashboard from './dashboard';
export const dynamic='force-dynamic';
export default function Page(){if(!process.env.NEXT_PUBLIC_SUPABASE_URL||!process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY)return <main className="home"><h1>Connect your database</h1><p>Configure the Supabase environment variables using the README, then restart the application.</p></main>;return <Dashboard/>}
