---
layout: post
title: "A Self-Hosted Minecraft-Style Game for Teamwork, Creativity and Coding"
categories: draft
label: Unit Plan
lesson_category: sel
standards_carrier: egaming_build_lab
excerpt_separator: <!--more-->
---

<!-- DRAFT NOTES (delete before publishing)
Short version of the Build Lab for administrators and the public. The long plan, with every detail, is now at https://luanti-classroom.porttack.com/plan/ (moved 2026-12-25). It no longer carries the standards widget: that was left behind in the move and needs a decision.
- Date and publish status are yours. Filename date is 2026-12-02. Category is `draft`.
- The earlier "What I don't know yet" section was cut at your request. The open questions (attention over a semester, supervising 50 screens) are still in the full plan.
- The privacy sentence keeps the long plan's "confirm with the records officer" advice and makes no legal claims. The legal detail stays on the plan page.
- Standards: the widget at the bottom is generated from learn (carrier egaming_build_lab), not written here.
- One image, assets/img/build-lab-hub.jpg: your 12/14 screenshot of the hub, cropped to the game window so nothing else on your desktop shows. A screenshot of a finished student build would still help. -->

My students need practice working with people they didn't choose, and there's no worksheet for it. So I'm trying a Minecraft-style game that we host ourselves, where students build in assigned teams and the subject is how they work together.

<!--more-->

Middle schoolers will do a hard collaborative task inside a game that they'd refuse on paper. I don't have to manufacture that engagement. What they need to practice is explaining an idea precisely enough that someone else can build it, disagreeing without making it personal, taking a critique without shutting down, and doing their part when nobody's watching.

![The hub: five gates in a row, labelled creative, ocean, survival, survival with PvP and museum](/assets/img/build-lab-hub.jpg)

*The hub. Students start here and walk through a gate to the place they are working in today.*

## What students do

Students work in teams that I assign, not teams of friends. The teams change several times over the semester. In the middle of the course the teams compete and are judged against posted criteria. At the end, the two teams that competed hardest against each other are merged to build one capstone together. Nobody is told why until the last day.

Every session has a posted goal about a social skill, a constrained challenge, a clock, and a short written reflection. Every session ends with work shown, critiqued in writing, and defended out loud. That structure is the course. The game is the medium.

## Is this just video games?

No, and it's a fair question. Take away the structure and it would be a game period. The building is never open-ended, and every session has something to write and something to show to other people.

## Why not Minecraft Education

Before we started, my students asked me to just give them Minecraft. I looked at Minecraft Education first. It needs Microsoft accounts and we're a Google district, and it costs about $5 per student each year. When I installed the current version on my own hardware, it wouldn't load its content library, on the school network or off it. So I used a free engine that we host ourselves. Once students were in, they stopped asking. Another teacher asked me what else it can do.

## Where the coding comes in

The same world can teach computer science. The game already has wiring in the style of Minecraft's redstone, and a free add-on called the Mesecons Luacontroller adds a programmable block. Students write real Lua code inside the game, and it controls things they've wired up: buttons and pressure plates on one side, doors, pistons and note blocks on the other. A door that opens when someone steps on a plate, waits five seconds, and closes again takes events, timers, conditionals and state. That's the same input, logic and output thinking my students use with micro:bits and ESP32s, except now it lives in a world they already care about. The code runs in a sandbox on our server with limits on time and memory, so a student's program can control their own build but can't reach anything else.

## Cost, student data and safety

- **Cost:** nothing. The software is free and open source (Luanti, with a Minecraft-style game on top). It runs on computers I already have in my classroom.
- **Student data:** students log in to our own server with a username (first name and last initial) and a password. There are no student email addresses, no outside accounts and no vendor. The server is on our school network and is not published anywhere. Self-hosting removes most of the usual vendor questions, but the district still owns the data, so I'd confirm the details with the district's records officer before relying on that.
- **Safety:** in-game text chat is off, and students talk out loud in the room. The server records who placed and removed blocks, so damage is traceable and can be undone.
- **Standards:** the work maps to social-emotional learning (CASEL and California's Transformative SEL), California computer science standards for grades 6 to 8, speaking and listening, and the career pathways it feeds. The details are below.

The [full plan](https://luanti-classroom.porttack.com/plan/) has the complete unit sequence, the rules I announce, the setup for the server, and the materials I use in class.
