# Ireland Day Counter

A calendar for counting days spent in Ireland against Revenue's residency day tests:
183 days in a calendar year, and 280 days across the current and previous year
(a year with 30 days or fewer counts as zero for the two-year test). Your own limits sit
below those lines and can be changed in the app (defaults: 180 and 279).

It's a single static page (`index.html`) that saves to a small Supabase database.
Opening it needs only the link and a passcode. No accounts.

## Setup (about 10 minutes)

1. **Supabase:** create a free project at supabase.com. Open **SQL Editor**, paste in
   `setup.sql`, **change the passcode on the last line**, and run it.
   Change it only in the SQL Editor. **Never commit your real passcode to this repo**: the repo is public.
2. **Keys:** in Supabase, open **Project Settings > API Keys**. Copy the Project URL
   and the publishable key (or the legacy `anon` key) into `config.js`.
3. **Hosting:** in this GitHub repo, go to **Settings > Pages**, set Source to
   "Deploy from a branch", choose `main` and `/ (root)`. The site appears at
   `https://<your-username>.github.io/<repo-name>/`.
4. **Keep-awake job:** `.github/workflows/keep-awake.yml` pings the database every 3 days.
   Check **Actions** is enabled for the repo.
5. Open the link, enter the passcode, and test: add a day on your phone, then reload on a computer.

## Changing the passcode

Run this in the SQL Editor (both devices will ask for the new passcode):

```sql
update public.ireland_tracker
   set id = encode(sha256(convert_to('NEW-PASSCODE', 'UTF8')), 'hex')
 where id = encode(sha256(convert_to('OLD-PASSCODE', 'UTF8')), 'hex');
```

## Security notes

- The Supabase URL and key in `config.js` are public by design. The table is locked;
  the page can only read or update the row that matches the passcode, and can't create rows.
- Anyone with the link **and** the passcode can see and edit the calendar. Use a long passcode.
- There's no limit on how many passcodes someone can try, which is why it needs to be long.
