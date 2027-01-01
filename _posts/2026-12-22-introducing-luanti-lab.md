---
layout: post
title: "Luanti Lab: A World of Worlds for Learning and Play"
date: 2026-12-22
categories: lesson-plans
excerpt_separator: <!--more-->
image: https://porttack.com/assets/img/luanti-lab-tower.jpg
---

<img src="/assets/img/luanti-lab-walk.gif" alt="A character walking through a meadow toward a tower in the game" style="float:right; width:44%; min-width:150px; margin:0 0 1em 1.2em; border-radius:4px;">

<img src="/assets/img/pixel-heart.svg" alt="A pixel heart" style="float:left; width:56px; margin:0.3em 1em 0.3em 0;">

Kids love Minecraft. My own children played it, and the teacher next door plays it. I never had the patience for computer games. But when my computer science unit petered out and some kids were struggling to engage, I decided to experiment. I created [Luanti Lab](https://luanti-classroom.porttack.com/). If I didn't like it, I could simply turn it off.

<div style="clear:both"></div>

<!--more-->

In the past, I've tried to get Minecraft and Minecraft Education working on my M-series Macs, but I struggled with the application itself and always felt the classroom management piece lacked most of the features I wanted. Plus, I had to pay for licensing just for a pilot. Some research last summer pointed me at a free, open-source engine, [Luanti](https://www.luanti.org/) (formerly Minetest), with a Minecraft-style game on top (VoxeLibre). With the Luanti option constantly in the back of my mind, one night in early December, I set up a classroom server with a few controls.

Students loved it. The key thing at first was that they didn't complain that it wasn't Minecraft, or that it was some knockoff. They were in a space and environment they loved. They built things. They even collaborated.

And a few griefed and spun up mobs. (I'm still not sure what those are.) So I added some controls for the next class.

<img src="/assets/img/luanti-lab-mountain.jpg" alt="A tall wooden house built against a mountain" style="float:left; width:44%; min-width:150px; margin:0.3em 1.2em 1em 0; border-radius:4px;">

Then they wanted survival. I listened and learned from them. But then a few kids attacked other kids. A student had to explain to me what PvP is. More controls went in.

For one day in December, we loaded Luanti on the computers in the classroom next door. Fun.

I created multiple worlds for the different modes different students wanted. That was a hassle. Why couldn't I just have one world with multiple modes within it?

So I built that. I call it [Luanti Lab](https://luanti-classroom.porttack.com/). <a class="lab-button" href="https://porttack.github.io/luanti-demo/">Demo</a>

## Five worlds in one

![The hub: five portals in a row, labelled creative, ocean, survival, survival with PvP and museum](/assets/img/build-lab-hub.jpg)

*Students start in the "hub" and walk through a portal. Each place has its own rules.*

- **Creative:** Students get their own plots. They can invite and disinvite others for collaboration. Curriculum challenges can happen here. Teachers can preserve builds in the museum (below).
- **Ocean:** Students also get "plots" here. Same idea as creative. I teach underwater robotics, so there's an ocean.
- **Survival:** Students can dig and build anywhere. They can't hurt each other, but they have to earn their supplies.
- **Survival with PvP:** This is the same as survival, but students are allowed to attack each other as they're used to in Minecraft.
- **Museum:** This is where student builds are preserved.    

What you're carrying in one place doesn't follow you into the next.

## Classroom management

<div class="lab-two">
<div markdown="1">

A panel beside the game lists my students and shows which world each one is in. From there a teacher can:

- pause one student or the whole class
- close a world, or stop a student from interacting
- decide who gets to play at all
- send a message to everyone's screens
- make teams, give out team roles and run capture the flag
- turn the sound off
- add a class list, or reset a forgotten password

Students log in to our own server with user IDs I create and they set their own passwords. My students log in with first name last initial. Students cannot create their own accounts. There are no student email addresses, no outside accounts and no vendor.

</div>
<a href="/assets/img/luanti-lab-teacher.png" title="See it full size"><img src="/assets/img/luanti-lab-teacher.png" alt="The teacher dashboard: a list of students with made-up names, their teams and which area each is in"></a>
</div>

## Why bother with a game

I still don't know if any of this is going to work. It can simply be a reward. It can also be more: a way to practice working with people you didn't pick, or a way into coding through add-ons. I have a lot of [lesson ideas](https://luanti-classroom.porttack.com/lessons/), and people have been teaching with Minecraft for years, so there is plenty to borrow. I hope something sticks.

<p style="text-align:right; margin-bottom:.4rem;"><em>Places our students built in during the first two weeks.</em></p>

{% include builds-slideshow.html %}

<div class="lab-try" markdown="1">

## Try it

Luanti Lab is free. The [Luanti Classroom site](https://luanti-classroom.porttack.com/) has what you need to run it yourself:

- [Play the teacher demo](https://porttack.github.io/luanti-demo/) in a browser, with nothing to install.
- [Set it up](https://luanti-classroom.porttack.com/#where-to-start) on your own Mac or on a server with Docker.
- Borrow the [lessons](https://luanti-classroom.porttack.com/lessons/) as I write them.

There's more to learn next semester.

</div>

<style>
  /* Titillium Web, the font luanti.org uses (SIL Open Font License, in /assets/fonts) */
  @font-face { font-family: "Titillium Web"; font-style: normal; font-weight: 400; font-display: swap; src: url("/assets/fonts/titillium-web-latin-400.woff2") format("woff2"); }
  @font-face { font-family: "Titillium Web"; font-style: italic; font-weight: 400; font-display: swap; src: url("/assets/fonts/titillium-web-latin-400italic.woff2") format("woff2"); }
  @font-face { font-family: "Titillium Web"; font-style: normal; font-weight: 600; font-display: swap; src: url("/assets/fonts/titillium-web-latin-600.woff2") format("woff2"); }
  @font-face { font-family: "Titillium Web"; font-style: normal; font-weight: 700; font-display: swap; src: url("/assets/fonts/titillium-web-latin-700.woff2") format("woff2"); }
  .post, .post h1, .post h2 { font-family: "Titillium Web", sans-serif; }
  .post h1, .post h2 { font-weight: 700; }
  /* borrowed from the Luanti Lab site: grass green, dirt brown and hard square shadows */
  .post-content h2 { clear: both; border-bottom: 4px solid #4f9d3a; padding-bottom: .2rem; }
  /* Luanti and Luanti Lab links in the story: the heavy weight the headings use */
  .post-content a[href^="https://luanti-classroom.porttack.com"], .post-content a[href^="https://www.luanti.org"] { color: #356b27; font-weight: 700; font-size: 1.08em; text-decoration: underline; }
  .post-content a.lab-button { display: inline-block; font-weight: 700; color: #fff; background: #1b1f23; border: 3px solid #1b1f23; box-shadow: 5px 5px 0 rgba(0,0,0,.3); padding: .15rem .9rem; margin-left: .8rem; vertical-align: middle; text-decoration: none; }
  .post-content a.lab-button:hover, .post-content a.lab-button:focus-visible { color: #fff; text-decoration: underline; }
  .post-content .lab-two img { display: block; width: 100%; height: auto; border-radius: 4px; }
  .post-content .lab-two > a { display: block; width: 12rem; max-width: 60%; margin: 0 auto 1rem; }
  @media (min-width: 600px) {
    .post-content .lab-two { display: grid; grid-template-columns: minmax(0, 1fr) 11rem; gap: 1.5rem; align-items: start; }
    .post-content .lab-two > a { width: auto; max-width: none; margin: 0; }
  }
  .post-content .lab-try { clear: both; border: 3px solid #1b1f23; border-left: 10px solid #7a5233; box-shadow: 6px 6px 0 rgba(0,0,0,.3); background: #fbfaf6; color: #1b1f23; padding: .2rem 1.2rem .4rem; margin: 2rem 0 1.5rem; }
  .post-content .lab-try h2 { margin-top: .8rem; }
  .post-content .lab-try a, .post-content .lab-try a[href] { color: #356b27; font-weight: 400; font-size: 1em; }
</style>

{% include blocky-walker.html %}
