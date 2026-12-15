# First administrator setup

1. Sign up on the website with the owner's email address.
2. Verify the email if Supabase email confirmation is enabled.
3. Open the Supabase dashboard for project `hbsazmdslhqzogryhoqh` and open SQL Editor.
4. Run this statement after replacing the email with the exact owner email:

```sql
update public.profiles
set role = 'admin', updated_at = now()
where id = (select id from auth.users where email = 'okhanday891@gmail.com' limit 1);
```

5. Sign out and sign back in on the website. The account page should show the admin dashboard.

Do not let users choose their own role in the signup form. The profile update grant deliberately excludes the `role` column. Never place a Supabase secret/service-role key in this frontend.
