---
layout: page
title: "Build Lab Day 1: Spot Finder"
permalink: /build-lab-day-1-spots/
---

<!-- DRAFT NOTES (delete before publishing)
Part of /build-lab-day-1/. Replaces the earlier 64-spot grid. Spot = class number times 20 for X, with Z set per room. Assumes "student number" means the number
on the class roster (1 to about 32). If you want to use the school ID number instead, say so and this changes. Teleport needs the teleport privilege,
see the run sheet. NOT tried on the real server: what the terrain looks like at Y 150 along X 20 to 640, Z 0 and Z 100. -->

<style>
  @media print { table { page-break-inside: avoid; } nav, header, footer, .site-header, .site-footer { display: none !important; } }
</style>

How students find their spot for [Build Lab Day 1](/build-lab-day-1/). Every student has a **class number** from the roster, and a spot comes from that number.

## The rule

- **X** (how far east) = your class number times 20.
- **Z** (how far north) = set by the room. Room 1 uses **Z = 0**. The room next door uses **Z = 100**. A third room would use **Z = 200**.

So class number 7 in Room 1 is X = 140 and Z = 0. Each spot is a square about 20 blocks wide, so build within about 8 blocks of your X and Z. Neighbors by number are neighbors in the game: students 1 to 4 sit next to each other, then 5 to 8, and so on. Those four are a pod and can help each other by talking.

## Getting there

Type this in the game chat, replacing the numbers with yours (from the table below):

1. Press `T`.
2. Type `/teleport X,150,Z` with no spaces, for example `/teleport 140,150,0`.
3. Press Enter. You land high in the air and fall to the ground at your spot.
4. If you end up inside a mountain or in water, tell your teacher.

To check where you are, press `F5`. It shows your X, Y and Z, and you may need to press it twice.

## Numbers and commands

| Class number | X | Room 1 (Z = 0) | Room 2 (Z = 100) |
|---|---|---|---|
| 1 | 20 | `/teleport 20,150,0` | `/teleport 20,150,100` |
| 2 | 40 | `/teleport 40,150,0` | `/teleport 40,150,100` |
| 3 | 60 | `/teleport 60,150,0` | `/teleport 60,150,100` |
| 4 | 80 | `/teleport 80,150,0` | `/teleport 80,150,100` |
| 5 | 100 | `/teleport 100,150,0` | `/teleport 100,150,100` |
| 6 | 120 | `/teleport 120,150,0` | `/teleport 120,150,100` |
| 7 | 140 | `/teleport 140,150,0` | `/teleport 140,150,100` |
| 8 | 160 | `/teleport 160,150,0` | `/teleport 160,150,100` |
| 9 | 180 | `/teleport 180,150,0` | `/teleport 180,150,100` |
| 10 | 200 | `/teleport 200,150,0` | `/teleport 200,150,100` |
| 11 | 220 | `/teleport 220,150,0` | `/teleport 220,150,100` |
| 12 | 240 | `/teleport 240,150,0` | `/teleport 240,150,100` |
| 13 | 260 | `/teleport 260,150,0` | `/teleport 260,150,100` |
| 14 | 280 | `/teleport 280,150,0` | `/teleport 280,150,100` |
| 15 | 300 | `/teleport 300,150,0` | `/teleport 300,150,100` |
| 16 | 320 | `/teleport 320,150,0` | `/teleport 320,150,100` |
| 17 | 340 | `/teleport 340,150,0` | `/teleport 340,150,100` |
| 18 | 360 | `/teleport 360,150,0` | `/teleport 360,150,100` |
| 19 | 380 | `/teleport 380,150,0` | `/teleport 380,150,100` |
| 20 | 400 | `/teleport 400,150,0` | `/teleport 400,150,100` |
| 21 | 420 | `/teleport 420,150,0` | `/teleport 420,150,100` |
| 22 | 440 | `/teleport 440,150,0` | `/teleport 440,150,100` |
| 23 | 460 | `/teleport 460,150,0` | `/teleport 460,150,100` |
| 24 | 480 | `/teleport 480,150,0` | `/teleport 480,150,100` |
| 25 | 500 | `/teleport 500,150,0` | `/teleport 500,150,100` |
| 26 | 520 | `/teleport 520,150,0` | `/teleport 520,150,100` |
| 27 | 540 | `/teleport 540,150,0` | `/teleport 540,150,100` |
| 28 | 560 | `/teleport 560,150,0` | `/teleport 560,150,100` |
| 29 | 580 | `/teleport 580,150,0` | `/teleport 580,150,100` |
| 30 | 600 | `/teleport 600,150,0` | `/teleport 600,150,100` |
| 31 | 620 | `/teleport 620,150,0` | `/teleport 620,150,100` |
| 32 | 640 | `/teleport 640,150,0` | `/teleport 640,150,100` |
