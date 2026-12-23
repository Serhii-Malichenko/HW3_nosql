
// =====================================================
// PART 3 — CYPHER QUERIES
// Query 1: Filter movies by genre and release year
// =====================================================

MATCH (m:Movie)-[:HAS_GENRE]->(g:Genre {name: 'Comedy'})
WHERE m.year >= 1995
RETURN
    m.title AS movie,
    m.year AS releaseYear,
    g.name AS genre
ORDER BY releaseYear DESC, movie
LIMIT 20;


// =====================================================
// Query 2: Top-rated movies with minimum rating count
// =====================================================

MATCH (m:Movie)<-[r:RATED]-()
WITH
    m,
    avg(r.rating) AS averageRating,
    count(r) AS ratingsCount
WHERE ratingsCount >= 50
RETURN
    m.title AS movie,
    m.year AS releaseYear,
    round(averageRating, 2) AS averageRating,
    ratingsCount
ORDER BY averageRating DESC, ratingsCount DESC
LIMIT 20;


// =====================================================
// Query 3: Analyze genre preferences by user age group
// =====================================================

MATCH (u:User)-[r:RATED]->(m:Movie)-[:HAS_GENRE]->(g:Genre)
WHERE u.age >= 35
RETURN
    g.name AS genre,
    count(r) AS ratingsCount,
    round(avg(r.rating), 2) AS averageRating
ORDER BY averageRating DESC, ratingsCount DESC;


// =====================================================
// Query 4: Find users with similar movie preferences
// =====================================================

MATCH (target:User {userId: 1})-[targetRating:RATED]->(m:Movie)
MATCH (similar:User)-[similarRating:RATED]->(m)
WHERE similar <> target
  AND targetRating.rating = similarRating.rating
WITH
    similar,
    count(m) AS matchingMovies
WHERE matchingMovies >= 5
RETURN
    similar.userId AS userId,
    matchingMovies
ORDER BY matchingMovies DESC
LIMIT 10;



// =====================================================
// Query 5: Recommend movies based on similar users
// =====================================================

MATCH (target:User {userId: 1})-[targetRating:RATED]->(ratedMovie:Movie)
MATCH (similar:User)-[similarRating:RATED]->(ratedMovie)
WHERE similar <> target
  AND targetRating.rating = similarRating.rating

WITH target, similar, count(ratedMovie) AS matchingMovies
WHERE matchingMovies >= 5

MATCH (similar)-[r:RATED]->(recommended:Movie)
WHERE r.rating >= 4
  AND NOT (target)-[:RATED]->(recommended)

WITH
    recommended,
    count(*) AS recommendationCount,
    avg(r.rating) AS averageRating
RETURN
    recommended.title AS movie,
    recommended.year AS releaseYear,
    recommendationCount,
    round(averageRating, 2) AS averageRating
ORDER BY recommendationCount DESC, averageRating DESC
LIMIT 10;




// =====================================================
// Query 6: Find short paths between users through movies
// =====================================================

MATCH (u1:User {userId: 1})-[:RATED]->(m1:Movie)
WITH u1, m1
LIMIT 20

MATCH (m1)<-[:RATED]-(u2:User)-[:RATED]->(m2:Movie)
WHERE u2 <> u1

RETURN
    u2.userId AS connectedUser,
    count(DISTINCT m1) AS sharedMovies,
    collect(DISTINCT m1.title)[0..5] AS commonMovies
ORDER BY sharedMovies DESC
LIMIT 10;

