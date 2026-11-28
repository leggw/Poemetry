# Poemetry

A small web app for discovering poetry one poem at a time. Read a random poem before seeing who wrote it, leave a quick reaction, and save the poems you want to return to.

Live Demo: [Poemetry](https://leggw.github.io/Poemetry/)

## Features

- Read sample poems and react with **Liked it**, **Neutral**, or **Didn’t like it**.
- Discover a poet after liking a poem.
- Save poems to a personal reading list.
- Write and preview poems, save drafts, submit to a pool, and withdraw submissions.
- Poems can contain up to 300,000 characters, enough for thousands of lines depending on line length.
- Optionally connect Supabase for email-link sign-in, private account data, and a shared pool of submitted poems.

## Run locally

Open `index.html` in a browser. The no-setup demo stores drafts, reactions, and sample bookmarks in that browser's `localStorage`. Live Supabase authentication requires serving the files from a local web server and configuring a Supabase project as described below.

## Set up Supabase

1. Create a Supabase project and open **SQL Editor**.
2. Run the contents of [`supabase/schema.sql`](supabase/schema.sql). It creates profiles, poems, votes, bookmarks, row-level security policies, and a private-to-authors reaction-count function. If you already set up the project with the earlier schema, also run [`supabase/migrations/20261127_increase_poem_body_limit.sql`](supabase/migrations/20261127_increase_poem_body_limit.sql) in the SQL Editor to raise the existing poem-length limit.
3. Copy the project's **Project URL** and **publishable key** (formerly called the anon key) into [`supabase-config.js`](supabase-config.js). These values are intended for browser use. **Never put a `service_role` or secret key in this app or repository.**
4. In Supabase **Authentication → URL Configuration**, set the site URL and add your local development URL and GitHub Pages URL to the allowed redirect URLs.
5. In **Authentication → Providers → Email**, enable email sign-in. The app sends a sign-in link.
6. Serve the repository over HTTP (for example, `python -m http.server`) and open the local address. GitHub Pages can host the same static files.

With Supabase configured, account poems, shared submissions, reactions to shared poems, and bookmarks of shared poems are stored in Postgres. Sample poems remain bundled with the app; reactions and bookmarks for those samples remain local to the browser. Account email addresses are not exposed in public profiles. Drafts and votes are protected with Row Level Security; authors see only aggregate reactions for their own submitted poems.

Without Supabase configuration, the app continues to run as a local-only demo. Existing browser data is preserved when the brand changes.

## License

This project is licensed under the [MIT License](LICENSE).
