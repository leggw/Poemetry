# Stillroom

A small web app for discovering poetry one poem at a time. Read a random poem before seeing who wrote it, leave a quick reaction, and save the poems you want to return to.

## What you can do

- **Read** a rotating selection of sample poems. React with **Liked it**, **Neutral**, or **Didn’t like it**, or skip a poem and come back to it later.
- **Discover a poet** after liking a poem. The app reveals the byline and lets you read more by the same poet.
- **Save poems** to a personal reading list.
- **Write and preview** a poem with its line breaks, stanza spacing, and indentation intact. Save a draft, try submitting it to the demo pool, or withdraw it back to drafts.

## Run locally

Clone this repository, then open `index.html` in your browser. The entire prototype is one file built with HTML, CSS, and vanilla JavaScript. It has no dependencies or build step.

## Host on GitHub Pages

Keep `index.html` at the root of `main`. In the repository, open **Settings → Pages**, choose **Deploy from a branch**, select **main** and **/(root)**, and save.

## Prototype status

The reading feed uses sample poems bundled with the app. Drafts, demo submissions, reactions, and bookmarks are stored in the current browser using `localStorage`. A demo submission changes the poem’s status under **My poems**. Each browser has its own data, and clearing site data removes that browser’s changes.

A future multi-user version could add sign-in, a shared pool of submitted poems, pen-name profiles, and private reaction summaries for authors. Supabase is one option for sign-in and shared storage while keeping the front end on GitHub Pages.
