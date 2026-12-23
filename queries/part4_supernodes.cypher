
// =====================================================
// PART 4 — SUPER-NODES ANALYSIS
// Query 1: Find movies with the highest number of ratings
// =====================================================

MATCH (m:Movie)<-[r:RATED]-()
RETURN
    m.movieId AS movieId,
    m.title AS movie,
    count(r) AS ratingsCount
ORDER BY ratingsCount DESC
LIMIT 20;



// =====================================================
// Query 2: Find users with the highest number of ratings
// =====================================================

MATCH (u:User)-[r:RATED]->()
RETURN
    u.userId AS userId,
    count(r) AS ratingsCount
ORDER BY ratingsCount DESC
LIMIT 20;



// =====================================================
// Query 3: Analyze degree distribution
// =====================================================

// User degree distribution
MATCH (u:User)
OPTIONAL MATCH (u)-[r:RATED]->()
WITH u, count(r) AS degree
RETURN
    'User' AS nodeType,
    round(avg(degree), 2) AS averageDegree,
    min(degree) AS minDegree,
    max(degree) AS maxDegree;

// Movie degree distribution
MATCH (m:Movie)
OPTIONAL MATCH (m)<-[r:RATED]-()
WITH m, count(r) AS degree
RETURN
    'Movie' AS nodeType,
    round(avg(degree), 2) AS averageDegree,
    min(degree) AS minDegree,
    max(degree) AS maxDegree;



// =====================================================
// Query 4: Inspect the most connected movie
// =====================================================

MATCH (m:Movie {movieId: 2858})<-[r:RATED]-(u:User)
RETURN
    m.title AS movie,
    count(r) AS totalRatings,
    count(DISTINCT u) AS uniqueUsers,
    round(avg(r.rating), 2) AS averageRating;


// =====================================================
// Query 5: Denormalize rating count on Movie nodes
// =====================================================

MATCH (m:Movie)
OPTIONAL MATCH (m)<-[r:RATED]-()
WITH m, count(r) AS ratingsCount
SET m.ratingsCount = ratingsCount;
