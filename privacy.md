---
layout: page
title: Privacy Policy
permalink: /privacy/
---
<!--
DRAFT NOTES, delete before publishing
- Written by Claude, 2026-12-13, from an audit of what this site loads, stores and sends, and modeled on the policy at learn.porttack.com/privacy/. The wording of the FERPA/children's paragraphs is simplified from that policy and not reviewed by a lawyer; those are legal claims for you to confirm.
- This site is different from your other sites: it DOES use Google Analytics (tag G-D1M0QW3Q9C, in _includes/google-analytics.html, switched on by google_analytics in _config.yml), Google Fonts, Google Custom Search, and three small tools that send what you type to other services. The policy says so. If you would rather not track visitors, remove the analytics tag and the analytics section here.
- SECURITY, not privacy: aibias.html (line 372) and aimodelcheck.html (line 13) contain a Google API key in the page source. The repository and the live site are public, so anyone can copy it and use your Google quota. Revoke or restrict that key in Google AI Studio / Google Cloud now, and decide whether those two pages should exist. I did not change the pages. Until the key is gone, the AI bias demo sends what you type to Google through that key.
- Not checked: whether every page includes the analytics tag (standalone HTML pages without a layout, such as aibias.html and passwordcheck.html, do not); how Google, GitHub, unpkg or the news sites that images are hot-linked from log requests; which posts embed which videos beyond the ones I found.
-->

Effective date: December 13, 2026

## Short version

This is a teacher's personal site: blog posts, lesson plans, slide decks and a few small classroom tools. It has no accounts, no comments and no forms, and it does not collect names, email addresses or anything you type into a page for itself.

It does measure visits. Most pages use **Google Analytics**, which counts page views and uses cookies to tell visits apart. A few pages and tools also use other services, such as Google Fonts, Google search, YouTube and an AI service, which see your request when you use them. Each one is listed below.

## How the site is built

The site is built with [Jekyll](https://jekyllrb.com/) and published through [GitHub Pages](https://pages.github.com/). Every page is compiled once into a plain HTML file, and GitHub serves those files to every visitor. There is no server-side application and no database run by this site. The source is public in the repository at [github.com/porttack/porttack.com](https://github.com/porttack/porttack.com).

## Google Analytics

Most pages on this site load Google's analytics script (Google Analytics 4, through Google Tag Manager). It records visits to the site: which pages are viewed, roughly where in the world the visit came from, what kind of device and browser it was, and how a visit got to the page. To do this it sets cookies in your browser and sends that information to Google. This site uses the reports to see what people read. It does not use them to identify anyone.

Google handles this information under [its own privacy policy](https://policies.google.com/privacy). You can stop Google Analytics from measuring you by turning off cookies for this site, by using a browser or extension that blocks tracking scripts, or with Google's [opt-out browser add-on](https://tools.google.com/dlpage/gaoptout). Some standalone tool pages do not load the analytics script.

## Other services that pages use

- **Google Fonts.** Page text is set in fonts loaded from fonts.googleapis.com, so Google sees your IP address and browser type when a page loads.
- **Google search.** The search pages use Google Programmable Search (cse.google.com). What you search for is sent to Google, which may set its own cookies. Google's privacy policy applies.
- **YouTube.** Some posts embed a YouTube video. When such a page loads, your browser contacts YouTube, and if you play the video YouTube's privacy policy applies. Where the privacy-enhanced player (youtube-nocookie.com) is used, YouTube says it does not store information about you until you play the video.
- **Code libraries.** The slide decks and a few tools load open source code from other hosts: unpkg.com (React and Babel), cdnjs.cloudflare.com and cdn.tailwindcss.com. Those hosts, and the networks that serve them, can see your IP address, browser type and which page asked.
- **Learn.porttack.com.** Lesson-plan posts show a "Standards alignment" panel by loading a script and data files from [learn.porttack.com](https://learn.porttack.com), a companion site by the same teacher, which is also hosted on GitHub Pages.
- **Pictures from other sites.** Some blog posts show pictures that are stored on the news or education sites they came from. Viewing the post asks those sites for the picture, so they see the request.

## Tools that send what you type to other services

Three small tools do this. Do not type anything you want to keep private into them.

- **Password Check** (`passwordcheck.html`). It works out how strong a password is in your browser. To check whether a password has appeared in a known data breach, it sends the first five characters of a one-way hash of what you type to the Have I Been Pwned range service (api.pwnedpasswords.com); the hash is not sent in full. To check whether it is made of real words, it also sends each part of what you type that is separated by spaces, one at a time, to a free dictionary service (api.dictionaryapi.dev). A password with no spaces is sent whole, as a single "word". Because of that second step, **do not type a password you actually use**; use a made-up example.
- **AI Bias demo** (`aibias.html`). The question you choose or type, and the answers it asks the AI to write, are sent to Google's Gemini AI service, which writes the replies. Google's policies apply to that text.
- **AI model check** (`aimodelcheck.html`). A teacher's test page that asks Google's Gemini service which models are available. It sends no text you type.

## What the site keeps in your browser

One quiz page (`rov26quiz1.html`) saves the quiz's leaderboard and which parts you have completed in your browser's local storage, under the names `slv-rov-quiz-leaderboard` and `slv-rov-quiz-completed`. That information stays on your own device and is not sent anywhere. You can remove it through your browser's site settings. Apart from the cookies that Google's scripts set (see above), this site sets no cookies of its own.

## Hosting and standard web server logs

This site is hosted by GitHub, Inc. through GitHub Pages. Like any web host, GitHub's infrastructure processes basic connection information (such as IP address, browser type and requested page) to deliver files. That is standard web server operation by the hosting provider, and it is not seen by whoever writes this site's content. GitHub's handling of that information is described in [GitHub's Privacy Statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement).

## Student information

This site collects no student names, grades, assignments or student work. The lesson plans, slides and worksheets are instructional material, not records about any individual student. The analytics described above are about visits to pages, not about identified people.

## Links to other sites

Posts and pages link to many outside sites. Those sites have their own privacy practices, which this policy does not cover.

## Children's privacy

This site is written for teachers, students and parents, and it does not ask anyone for personal information. The analytics and other services described above may still receive technical information, such as an IP address, from any visitor, including a child. If you are a parent or teacher and have a concern, please get in touch.

## Changes to this policy

If this site adds something that changes what is described above (a form, a comment system, another analytics or advertising service, an embedded tool that sends data), this page will be updated first, with a new effective date. The history of this page is public in the [site's repository](https://github.com/porttack/porttack.com/commits/main/privacy.md).

## Questions

Questions about this policy can be sent to the email address in the footer of this site, or filed as an issue on the [public repository](https://github.com/porttack/porttack.com/issues).
