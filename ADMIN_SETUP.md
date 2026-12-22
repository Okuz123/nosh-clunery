# NOSH owner and administrator access

## First owner account

1. Create a normal customer account on the NOSH website using the restaurant owner's email address.
2. Verify the email if Supabase email confirmation is enabled.
3. In the Supabase dashboard for project `hbsazmdslhqzogryhoqh`, open SQL Editor.
4. Run the statement below after replacing `OWNER_EMAIL_HERE` with the exact email used for the owner's account:

```sql
update public.profiles
set role = 'owner', updated_at = now()
where id = (
  select id
  from auth.users
  where lower(email) = lower('OWNER_EMAIL_HERE')
  limit 1
);
```

5. Sign out and sign back in on the NOSH website. The owner role opens the private Owner Command Centre.

## Administrator and staff access

- The owner can invite administrators from the Team Access section. Each invited administrator receives their own secure Supabase Auth invitation and sets their own password.
- Staff accounts can manage daily operations but cannot access owner-only customer telemetry, team governance, or website-wide owner settings.
- Admin accounts can access customer directory and operational reporting. Owner-only actions remain restricted to the owner/superowner roles.
- Do not change an owner or superowner profile through the ordinary role dropdown. Use the protected owner workflow for permitted team actions.

## Security

- Never let customers choose their own role at signup.
- Never put a Supabase service-role key in frontend code or in a public repository.
- Keep the Edge Function `owner-console` deployed with JWT verification enabled. It performs server-side role checks for owner-only operations.
- If the owner's account is changed or replaced, verify the role in `public.profiles` before signing in to the owner console.
