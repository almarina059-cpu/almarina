# AL-MARINA DATES: hosting on the client's own accounts

Everything lives in accounts owned by the client. Nothing stays on the developer's accounts.

1. Supabase (database and login): client signs up at supabase.com with their own email, creates a project (Mumbai region), and saves the database password.
2. SQL Editor: paste all of supabase_setup.sql and Run. Run it once only.
3. Authentication settings: turn OFF "Allow new users to sign up" and OFF "Confirm email".
4. Authentication, Users, Add user (auto confirm): create the owner and every staff member with an email and a strong password.
5. SQL Editor: run the last (commented) line of supabase_setup.sql after removing the comment marks and putting the owner's real email in place of OWNER-EMAIL-HERE.
6. Project Settings, API: copy the Project URL and the publishable (anon) key into config.js. Never use the secret or service_role key.
7. Hosting: sign up at netlify.com with the client's email, open app.netlify.com/drop, drag the whole al-marina-app folder onto it. Cloudflare Pages Direct Upload also works.
8. Check yourlink/config.js shows the key and yourlink/supabase.js shows a long file.
9. Log in as owner, open Setup: fill shop details, paste the variety names, add a photo for each.
10. On each staff phone: open the link in Chrome, log in, Add to Home screen.
11. Test: airplane mode, make a bill, switch back online, see it in the owner's Reports.

Updating later: change files, then drag the folder onto the same Netlify site again.
