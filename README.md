# MotionCraft AI — Free-Tier Motion Video SaaS Starter

MotionZ Pro-এর আদলে তৈরি একটি **React + Vite + Tailwind CSS** SaaS স্টার্টার প্রজেক্ট। এটি **Supabase** (Google লগইন ও ডাটাবেস) এবং **Cloudflare Workers AI (BYOK)** ইন্টিগ্রেশনসহ রেডি করা আছে।

---

## ১. লোকাল কম্পিউটারে চালু করার নিয়ম

```bash
npm install
npm run dev
```

ব্রাউজারে `http://localhost:5173` ওপেন করুন। `.env` সেট না করলেও **"Explore Studio in Demo Mode"** বাটনে ক্লিক করে ড্যাশবোর্ড ও সিন জেনারেটর টেস্ট করতে পারবেন।

---

## ২. Supabase সেটআপ (ফ্রি টায়ার)

1. [supabase.com](https://supabase.com)-এ একটি ফ্রি প্রজেক্ট তৈরি করুন।
2. **SQL Editor**-এ গিয়ে `supabase/schema.sql` ফাইলের পুরো কোড পেস্ট করে **Run** করুন।
3. **Authentication > Providers > Google** চালু করুন এবং Google Cloud Console থেকে Client ID/Secret বসান।
4. **Settings > API** থেকে `Project URL` এবং `anon public key` কপি করুন।
5. প্রজেক্টের রুটে `.env.example` কপি করে `.env` নামে সেভ করুন এবং আপনার কীগুলো বসান:

```env
VITE_SUPABASE_URL=https://your-project-id.supabase.co
VITE_SUPABASE_ANON_KEY=your-supabase-anon-public-key
```

---

## ৩. Cloudflare Workers AI (BYOK) ও CORS Proxy সেটআপ

* ইউজাররা ড্যাশবোর্ডের **API Keys (BYOK)** পেজে তাদের নিজস্ব Cloudflare Account ID এবং API Token বসাবে (Cloudflare প্রতিদিন ফ্রি ১০,০০০ নিউরন দেয়)।
* সরাসরি ব্রাউজার থেকে Cloudflare API কল করলে অনেক সময় **CORS ব্লক** হতে পারে। এটি সমাধানের জন্য `cloudflare-worker/proxy.js` ফাইলটি Cloudflare Workers (ফ্রি টায়ার)-এ ডিপ্লয় করে পাওয়া URL টি **API Keys > Optional CORS Proxy URL** ঘরে (বা `.env`-এর `VITE_CF_PROXY_URL`-এ) বসিয়ে দিন।

---

## ৪. Vercel-এ ফ্রি হোস্টিং

1. প্রজেক্টটি GitHub-এ পুশ করুন।
2. [vercel.com](https://vercel.com)-এ GitHub রিপোজিটরি ইম্পোর্ট করুন।
3. **Environment Variables**-এ `.env`-এর মানগুলো (`VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`) যোগ করে **Deploy** ক্লিক করুন।

---

## ৫. পরবর্তী ধাপ (Video Rendering Engine)

সিন জেনারেটর ও ডাটাবেস রেডি হয়ে গেলে ব্রাউজারেই MP4/WebM রেন্ডারিংয়ের জন্য নিচের যেকোনো একটি যুক্ত করতে পারেন:
* **HTML5 Canvas + MediaRecorder API** (সবচেয়ে হালকা, ফ্রি ও দ্রুত)
* **FFmpeg.wasm** (ব্রাউজারেই প্রফেশনাল MP4 এক্সপোর্ট ও অডিও মিক্সিং)
