/* =====================================================================
   Case 4 : Analysing Performance Metrics for the Indian Premier League
   Author : Hriday Pratim Barman
   Database : PostgreSQL (pgAdmin) · database IPL_Performance
   Data   : 950 matches, one row per match (2008 - 2022)
   Note on the data
     - Each row is one match. A team appears either in team or in
       opponent_team, so "matches played" counts both columns.
     - match_result holds the NAME of the winning team (not 'Win'/'Loss');
       4 no-result matches are written as NA (see Setup 5).
     - runs_scored, wickets_lost and overs_faced belong to the side in the
       team column; runs_conceded and wickets_taken describe the other side.
     - Missing values in the CSV are written as NA, so NA is imported as NULL.
     - The CSV also carries a Season column, kept in the table so the
       file imports as it is.
   ===================================================================== */


-- Setup 1. Create the database
CREATE DATABASE "IPL_Performance";


-- Setup 2. Create the matches table (match_id is unique for every row, so it is the primary key)
CREATE TABLE matches (
    match_id          INT PRIMARY KEY,
    team              VARCHAR(50),
    opponent_team     VARCHAR(50),
    match_date        DATE,
    venue             VARCHAR(50),
    season            VARCHAR(10),
    runs_scored       INT,
    wickets_lost      INT,
    overs_faced       DECIMAL(4,1),
    runs_conceded     INT,
    wickets_taken     INT,
    match_result      VARCHAR(50),
    man_of_the_match  VARCHAR(50)
);


-- Setup 3. Import the CSV (pgAdmin: right-click matches > Import/Export, Format csv, Header on, Delimiter , , NULL string NA)
-- Same import written as a command:
-- \copy matches FROM 'Case_4_Data_-_SQL_Basics_-_matches.csv' WITH (FORMAT csv, HEADER true, NULL 'NA');


-- Setup 4. Check the import
SELECT COUNT(*)                 AS total_rows,
       COUNT(DISTINCT match_id) AS unique_matches,
       COUNT(match_result)      AS matches_with_result,
       COUNT(venue)             AS matches_with_venue,
       MIN(match_date)          AS first_match,
       MAX(match_date)          AS last_match,
       COUNT(DISTINCT team)     AS team_names,
       COUNT(DISTINCT venue)    AS venues
FROM   matches;


-- Setup 5. Check what match_result holds (a team name, or Win / Loss / Tie?)
SELECT CASE WHEN match_result IS NULL OR match_result = 'NA' THEN 'No result'
            WHEN match_result IN ('Win', 'Loss', 'Tie')      THEN 'Win / Loss / Tie word'
            WHEN match_result = team                         THEN 'Name of team'
            WHEN match_result = opponent_team                THEN 'Name of opponent_team'
            ELSE 'Other' END                                 AS match_result_holds,
       COUNT(*)                                              AS matches
FROM   matches
GROUP  BY 1
ORDER  BY matches DESC;


-- Setup 6. Check which side the team column records (winning margin by winner)
SELECT CASE WHEN match_result = team THEN 'team column won'
            ELSE 'opponent_team won' END                     AS winner,
       COUNT(*)                                              AS matches,
       SUM(CASE WHEN (match_result = team AND runs_scored > runs_conceded)
                  OR (match_result = opponent_team AND runs_conceded > runs_scored)
                THEN 1 ELSE 0 END)                           AS winner_scored_more,
       ROUND(AVG(ABS(runs_scored - runs_conceded)), 1)       AS avg_winning_margin_runs
FROM   matches
WHERE  match_result IN (team, opponent_team)
GROUP  BY 1;


-- Q1. Total matches won by each team (the winner's name is stored in match_result)
SELECT match_result AS team,
       COUNT(*)     AS matches_won
FROM   matches
WHERE  match_result IS NOT NULL
  AND  match_result <> 'NA'
GROUP  BY match_result
ORDER  BY matches_won DESC;


-- Q2. Teams with average runs_scored above 130 and more than 50 matches played
--     (matches played counts both team and opponent_team; the average uses the
--      rows where the team's runs_scored is recorded)
WITH played AS (
    SELECT team AS team FROM matches
    UNION ALL
    SELECT opponent_team FROM matches
),
match_count AS (
    SELECT team, COUNT(*) AS matches_played
    FROM   played
    GROUP  BY team
),
batting AS (
    SELECT team,
           COUNT(*)         AS innings_recorded,
           AVG(runs_scored) AS avg_runs
    FROM   matches
    GROUP  BY team
)
SELECT b.team,
       m.matches_played,
       b.innings_recorded,
       ROUND(b.avg_runs, 2)              AS avg_runs_scored
FROM   batting b
JOIN   match_count m ON m.team = b.team
WHERE  b.avg_runs > 130
  AND  m.matches_played > 50
ORDER  BY avg_runs_scored DESC;


-- Q3. Matches where the team lost fewer than 3 wickets
SELECT match_id,
       team,
       runs_scored,
       wickets_lost
FROM   matches
WHERE  wickets_lost < 3
ORDER  BY match_id;


-- Q4. Average runs conceded across all matches, rounded to two decimal places
SELECT ROUND(AVG(runs_conceded), 2) AS avg_runs_conceded
FROM   matches;


-- Q5. Matches played at venues starting with the letter 'M'
SELECT match_id,
       match_date,
       venue,
       team
FROM   matches
WHERE  venue LIKE 'M%'
ORDER  BY match_date;


-- Q6. Total runs scored and run rate (total runs / total overs faced) for each team
--     (overs are recorded only for the side in the team column, so runs and overs come from the same rows)
SELECT team,
       SUM(runs_scored)                                    AS total_runs,
       SUM(overs_faced)                                    AS total_overs,
       ROUND(SUM(runs_scored) / SUM(overs_faced), 2)       AS run_rate
FROM   matches
GROUP  BY team
ORDER  BY total_runs DESC;


-- Q6b. Total runs scored and run rate across all teams together
SELECT SUM(runs_scored)                                    AS total_runs,
       SUM(overs_faced)                                    AS total_overs,
       ROUND(SUM(runs_scored) / SUM(overs_faced), 2)       AS run_rate
FROM   matches;


-- Q7. Top 3 teams by total wickets taken, only teams with more than 200 wickets
--     (a team listed as opponent_team took the wickets the team column lost)
WITH wickets AS (
    SELECT team AS team, wickets_taken AS wickets FROM matches
    UNION ALL
    SELECT opponent_team, wickets_lost FROM matches
)
SELECT team,
       COUNT(*)     AS matches_played,
       SUM(wickets) AS total_wickets_taken
FROM   wickets
GROUP  BY team
HAVING SUM(wickets) > 200
ORDER  BY total_wickets_taken DESC
FETCH  FIRST 3 ROWS WITH TIES;
