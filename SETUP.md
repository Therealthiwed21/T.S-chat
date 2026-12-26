# T. S chat — setup guide

This is a shareable, installable web app (PWA). It includes email/password accounts, unique usernames, username search, friend requests, private 1-to-1 text chat, realtime incoming messages, and free red/blue neon styling.

## Important: what is and isn't included
- Included: accounts, username search, friend requests, realtime text DMs, installable phone app shortcut, three free color themes.
- Not included yet: voice/video calls, GIF picker, voice notes, push notifications, group chats, image uploads, phone-number/SMS login.
- The app is not hosted for you. You must connect a Supabase project and deploy it to a static host before friends can use it.
- Never publish a Supabase `service_role` key. Only use the anon/public key in `config.js`.
- Email confirmation may be required by Supabase. Use an email address you control; do not share passwords or verification codes.

## 1. Create the free backend
1. An adult helping with the project can create a project at https://supabase.com (check current free-plan limits).
2. In the project dashboard, open **SQL Editor**, create a query, paste all of `schema.sql`, and run it.
3. Open **Project Settings → API** (or API Keys). Copy the Project URL and the anon/public key.
4. Open `config.js` and replace the two `PASTE_...` values. Do not use a secret/service-role key.
5. In Supabase **Authentication → URL Configuration**, add your deployed website URL to Site URL and Redirect URLs.
6. For a quick test, Authentication → Providers → Email should be enabled. Configure email confirmation as desired; keeping confirmation on is safer.

## 2. Deploy the app
1. Upload all files in this folder to a static website host that supports HTTPS, such as GitHub Pages or Netlify.
2. Set the deployed URL as the Supabase auth Site URL / Redirect URL.
3. Open the HTTPS link on your phone. On Android Chrome, use **⋮ → Install app** or **Add to Home screen**. On iPhone Safari, use **Share → Add to Home Screen**.
4. Send the website link to friends. They each create their own account and choose a unique username.

## 3. Test with a friend
1. Both users sign up and confirm their emails if asked.
2. One user searches the other's exact username in **Add friends** and sends a request.
3. The other user opens **Add friends → Friend requests** and accepts.
4. Both open **Friends & chats** and tap the friend to message.

## 4. Safety and privacy
- The app searches public usernames, not email addresses or phone numbers.
- Friend requests and messages are restricted by database row-level security policies.
- Block/report, moderation, age-appropriate community controls, and robust abuse prevention should be added before inviting a large group.
- Do not put your home address, school details, phone number, passwords, or verification codes in your profile or chats.
- An adult should review hosting, privacy settings, and the backend configuration before real use.

## Troubleshooting
- “Setup needed”: `config.js` still has placeholder values.
- Sign-up fails: check username format (3–20 letters, numbers, underscores), email confirmation, and Supabase logs.
- Username already taken: choose another unique username.
- Friend search does not work: ensure `schema.sql` ran successfully and both accounts are signed in.
- Messages do not arrive live: verify `messages` is included in the `supabase_realtime` publication.
