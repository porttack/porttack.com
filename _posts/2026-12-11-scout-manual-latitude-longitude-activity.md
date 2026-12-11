---
layout: post
title: "Finding a Hurricane's Eye: From x and y to Latitude and Longitude"
categories: draft
label: Lesson Plan
excerpt: "One of the Scout 2027 tasks has the team read the latitude and longitude of a hurricane's eye off a map, in degrees and minutes. A two-page worksheet for 7th grade that starts with plain x and y, then moves to the real Earth."
---

<!-- DRAFT NOTES (delete before publishing)
- Date and publish status are yours. Filename date is just today (2026-12-11).
- Source is the 2027 SCOUT Manual (MATE ROV Competition), Task 2.2 "Video Review: AI Predictions From Satellite Imagery" (the hurricane eye). In the manual: scoring is 10 points, the answer must be within 5 arcminutes of a degree, it must be reported in degrees, minutes and seconds, and the team gets one try. Their worked example is 18°28'N, 153°11'W. I did not copy it into the worksheet; it is the warm-up below.
- The worksheet stops at minutes. The competition also wants seconds, so I left that for the teacher to add if a team needs it (see "Going further").
- The hurricane, the ship and the numbers are made up. Hilo (19°43'N, 155°05'W) is a real place, rounded from memory. Check it before you print if you care.
- The opening paragraph is a placeholder in your voice. Replace it with something that actually happened in class.
- No lesson_category set. Pick one (coding? hardware? society?) and add the slug to that category's carrier in learn, then run tools/publish_standards.sh. Standards not listed; I did not want to guess.
- Not viewed in a browser by you yet. I only rendered the PDF to check that each page fits on one sheet. On page 1 the "Eye" label overlaps the spiral a little.
- The manual says the practice examples are on the MATE Competition Class page. I did not look for the link.
-->

Task 2 in the 2027 Scout manual has a job that has nothing to do with the robot. The team gets a map of the Pacific with a hurricane on it and has one try to say where the eye is, in latitude and longitude, within 5 arcminutes. The points are all or nothing, so before we build anything, we spend a period on how to read a map.
<!--more-->

The trick is that kids already know most of it. It's the coordinate plane from math class, with different names on the axes.

## Learning goals

Students can:

1. Read and plot points as (x, y), across first, then up.
2. Say which of latitude and longitude is x and which is y.
3. Read a position off a map in degrees and minutes, within 5 minutes.
4. Convert degrees and minutes to a decimal, and explain why west is negative.

## Materials

- [The worksheet](/latlong-worksheet/), two pages, one sheet front and back. Page 1 is a 0 to 10 grid. Page 2 is a map from 16°N to 22°N and 150°W to 156°W with ticks every 10 minutes.
- [The curved-map sheet](/latlong-worksheet-curved/), one page, for a second day or early finishers. Same part of the Pacific, drawn the way a globe gets flattened.
- Pencils and a ruler per student.
- A world map or globe for the five-minute launch.

## The period

**Launch (5 min).** Ask where the nearest airplane or ship is and how you would tell someone. Kids say "over there." Say that a ship's captain can't say "over there," and ask what you would need. Let them get to "two numbers."

**Page 1 (15 min).** x and y. Students plot the storm track and notice it moves 2 across and 1 up every day, so they can predict days 5 and 6. The last question is the bridge: the island has the smaller x, so it is farther west. Bigger x means farther east. Latitude and longitude run on the same rule.

**Bridge (5 min).** Put the map on the board. Longitude runs east and west, so it is x. Latitude runs north and south, so it is y. Two differences from math class. The numbers carry a letter (N, S, E, W) instead of a plus or minus sign. And a degree is cut into 60 minutes, like an hour, not into tenths.

**Page 2 (20 min).** Work the Hilo question together, to the nearest degree. Then students do the ship and the eye on their own. Walk around and watch the minutes. The common mistake is reading the ticks as tenths of a degree. They are sixths: six ticks of 10 minutes each. The last question trades coordinates with a partner, which is a good check because a wrong sign puts the point in the wrong ocean.

**Close (5 min).** Show the manual's own example, 18°28'N, 153°11'W, and ask students to find it on their map. It lands southeast of the Big Island. Read the 5-minute rule out of the manual (p. 24).

## Answer key

**Page 1**

1. Island (3, 8). Ship (8, 2). Eye (6, 5).
2. Day 4 lands on the eye, (6, 5).
3. 2 across, 1 up.
4. Day 5 (8, 6). Day 6 (10, 7).
5. No. The storm passes through (8, 6), which is directly above the ship at (8, 2), four units north. It is not in the path, though a student who says "close" is right too.
6. The ship. Its x is 8 and the island's is 3, and bigger x is farther east.

**Page 2**

1. Longitude is x. Latitude is y.
2. Hilo is 20°N, 155°W. It is really 19°43'N, 155°05'W, so rounding up to 20 surprises some kids.
3. Ship: 20°30'N, 151°15'W.
4. Eye: 17°43'N, 152°22'W. Accept 17°38' to 17°48' and 152°17' to 152°27', the manual's 5-minute tolerance.
5. 17 + 43/60 = 17.72, and 152 + 22/60 = 152.37, so the point is x = −152.37, y = 17.72.
6. Partner check. No key.

**Curved-map sheet** (the map is the same ocean with a different grid; 153°W is the only straight longitude line)

1. Longitude lines get closer together going north.
2. Latitude lines curve up at the ends, like a smile.
3. Hilo 20°N, 155°W. Ship (really 25°10'N, 143°00'W) 25°N, 143°W.
4. Yes. 153°W is the straight line.
5. Eye is really 16°20'N, 147°40'W. Accept 15°50' to 16°50'N and 147°10' to 148°10'W. I widened the tolerance to 30 minutes because estimating between curved lines is much harder than reading ticks on a flat grid.
6. 5 nautical miles. 60 nautical miles in a degree. (One minute of latitude is one nautical mile.)
7. Open answer. Looking for the idea that a sphere can't be flattened without stretching or tearing something.

I do not know whether the competition map is straight-gridded or curved. The manual only says the map has longitude and latitude lines. If you know, say so in the intro and drop whichever sheet doesn't apply.

## Going further

- **Seconds.** The competition wants degrees, minutes and seconds. One minute is 60 seconds, same idea one level down. Hand students the manual's 18°28'N, 153°11'W and have them write it as a decimal.
- **Why west is negative.** Longitude counts from a line through Greenwich, England. Going west from it, the numbers get more negative. This is the same number line as the x-axis, rotated onto a globe.
- **Use it.** Have the team reading the map on competition day practice with the practice examples from the manual's Product Demonstration Resources section.

(Source: 2027 SCOUT Manual, MATE ROV Competition, Task 2.2, p. 24. Paraphrased.)
