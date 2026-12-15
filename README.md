# Historical Fantasy Basketball Investigation
Investigating how Fantasy Basketball would look like across different eras in the NBA. This is considering categories leagues in Fantasy Basketball, and giving the user tons of freedom to investigate themselves. Everything is calculated through z-scores, based on how many standard deviations a statistical category was from the mean of the whole league for that season/league.

Raw data gotten from: https://www.kaggle.com/datasets/sumitrodatta/nba-aba-baa-stats/data

I had previously done a similar project on Mathematica before, which can be found here: https://community.wolfram.com/t/nba-player-ranking-in-fantasy-basketball-9-cat-mode-mean-category-scores-and-z-score/25387

I have since improved a lot on coding, had more ideas to implement, and also wanted to learn Julia, so this was coded on Julia. This project is significantly more space efficient, and around 50 times faster than the previous one that can be found above.

## Main investigated questions
1. What are the best/worst individual fantasy basketball seasons taken into account the season they happened in, including comparing seasons across eras?
2. What individual players had the biggest impact (positive and negative) on just a single statistical category across NBA history?
3. How would best/worst seasons look if punting (sacrificing a category so it is not a part of z-score calculation) implemented?

## Main challenges
1. What to do about low sample size? I decided to cut off a player's individual season from the dataset if they played less than
2. What to do about when certain statistical categories were not taken into account? Eras are divided and noted on what statistical categories were being tracked across time. Considering that ABA and NBA started tracking certain stats at different times, the mean and std of a season is done individually for leagues as well, and ABA and NBA have the option to be merged, but can also be treated individually.
3. What to do about ft% and fg% since players who take a higher volume have more affect on the category? Mean for ft% and fg% are calculated from summing up all attempts and makes throughout a season, and an impact score is calculated for players instead, taking into account their volume.
4. Is Shaq a bad basketball player? No, despite posting up z-scores of around -8 (horrible) on ft% each season. Also, since punting is a valid fantasy strategy, calculating z_scores by punting 1, 2, or 3 categories is also allowed (this will make the worst 3 statistical categories not a part of the calculation if their z_score is negative). Categories punted will have an asterisk next to them to show they are not taken into account.

## Discoveries I Find iNTERESTING
1. For standard 9-cat, greatest Fantasy Basketball season of all time is 2019 James Harden, when he led the league in scoring with 36 ppg, and was also the most impactful ft% player, as well as putting up a positive z-score in every category but TOV.
2. Combining eras, number of seasons a top fantasy player has in the top 200 individual seasons of all time is: LeBron James -> 12, Michael Jordan -> 9, Kareem Abdul-Jabber -> 11, Kevin Durant -> 11, Larry Bird -> 8, James Harden -> 9, Anthony Davis -> 8, Hakeem Olajuwon -> 7
3. 2026 has 6 players make it to the top 200 individual seasons of all time list (Jokic, Shai, Wembanyama, Doncic, Maxey, Kawhi Leonard)
4. Some of the individual greatest contributions to a statistical category came from early 80s players who shot threes. 1984 Darrell Griffith got a massive z_score of 9.6 from making 1.1 3pm. This would be below average in 2026. Most of rest highest z_scores came from outlier shot-blockers such as 1985 Mark Eaton with a z_score of 8.2. He averaged 5.6 blocks this season.
5. Out of the 200 worst z_scores for a statistical category 129 came from ft%, 62 came from turnovers, and 9 came from fg%. First 15 spots are all from poor free-throw shooting, and Shaq holds 10 of those spots, peaking at a z_score of -10.0 in 2001. He shot 51.3% from the free-throw line with a league-leading 13.1 free-throw attempts per game.
6. With 1 category punted, 1991 Michael Adams with his bad -4.35 fg% z_score ignored becomes the 27th best fantasy basketball season of all time. He was not even selected as an all star this season despite averaging 26.5 ppg and 10.5 apg under the famously rapid Denver Nuggets offense.

## Further Notes
Julia code has been hand-written, however anything under "Website" has been primarily written by Claude Opus 5.5 (so the UI is its while algorithm is mine). Algorithm for the final calculations just been transferred over from Julia to Javascript since I could not figure out how to run Julia files from a website hosted on GitHub. The Data/Player_Z_scores/z_scores file and raw data file are included in the project despite not being good practice so they can remain precomputed.

Bonus Challenge! Figure out what my favorite data structure is.
