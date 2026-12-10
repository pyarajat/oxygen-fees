# Oxygen Cricket Academy fees

A live fees register and cash book for the academy. It is a single page (`index.html`) served by GitHub Pages; data and logins live in Supabase.

## What it does

- **Fee register:** each student, each month, marked Paid, Part paid or Pending, with the amount, Cash or Online, the date and a note.
- **Cash book:** fees plus other money in and expenses, with cash in hand and online balance.
- **Students:** add, edit, mark left, or paste many at once.
- **Staff:** the admin decides who can sign in, as Admin (can update) or View only.
- **Live:** every signed-in screen updates the moment something is saved.

## How access works

1. An admin adds a person's email on the **Staff** tab.
2. That person opens the site, picks **Create your password**, and confirms from their inbox.
3. They sign in. Anyone whose email is not on the staff list sees no data.

Security is enforced in the database (Supabase row level security), not by the page. The key in `index.html` is Supabase's publishable key, which is designed to be public.

## Supabase objects

The Supabase project is `oxygen-cricket-fees` (Mumbai). To rebuild it, run `supabase/setup.sql` in a new project's SQL Editor, then add the first admin. Everything for this app starts with `fees_`: the tables `fees_members`, `fees_students`, `fees_payments`, `fees_ledger`, and the functions `fees_role`, `fees_is_member`, `fees_is_admin`.
