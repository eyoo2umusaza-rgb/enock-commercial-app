// Network first; offline it opens only the copy saved by this version
const CACHE='ec-app-v2';
const CDN='https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.45.0';
self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>c.addAll(['./','./index.html',CDN].map(u=>new Request(u,{cache:'reload'})))).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(self.clients.claim())});
self.addEventListener('fetch',e=>{
  const r=e.request,u=new URL(r.url);
  if(r.method!=='GET'||(u.origin!==location.origin&&u.hostname!=='cdn.jsdelivr.net'))return;
  const page=r.mode==='navigate';
  e.respondWith((async()=>{
    const c=await caches.open(CACHE);
    try{
      const res=await fetch(page?new Request(r.url,{cache:'no-cache'}):r);
      if(res.ok){await c.put(r,res.clone());if(page){await c.put('./',res.clone());await c.put('./index.html',res.clone())}}
      return res;
    }catch(err){
      return (await c.match(r,{ignoreSearch:true}))||(page&&await c.match('./index.html'))||Response.error();
    }
  })());
});
