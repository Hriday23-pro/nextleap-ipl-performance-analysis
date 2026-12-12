# IPL Performance Analysis

A PostgreSQL case study exploring team and match performance in the Indian Premier League (IPL). The analysis answers practical questions about wins, scoring, bowling, venues, and run rates.

## Files

- [Analysis report (PDF)](IPL_Performance_Analysis.pdf)
- [SQL queries](IPL_Performance_Analysis.sql)

## Questions covered

1. Matches won by each team
2. Teams averaging over 130 runs across more than 50 matches
3. Matches with fewer than 3 wickets lost
4. Average runs conceded, rounded to two decimal places
5. Matches at venues beginning with M
6. Total runs and overall run rate
7. Top three teams by wickets taken, among teams with more than 200 wickets

## Data and setup

Create a PostgreSQL database and a matches table using the schema in the case brief, then import the supplied CSV dataset before running the queries. The dataset itself is not included in this repository.

The case brief identifies match_id as the unique match identifier while listing team and opponent-level statistics in a single table. If the CSV contains one row per team per match, confirm the table grain and choose a primary key that uniquely identifies each row before import.
