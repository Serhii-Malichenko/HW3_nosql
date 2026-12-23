
// =====================================================
// PART 2 — DATA IMPORT
// Step 1: Constraints and indexes
// =====================================================

// Unique identifiers
CREATE CONSTRAINT user_id_unique IF NOT EXISTS
FOR (u:User)
REQUIRE u.userId IS UNIQUE;

CREATE CONSTRAINT movie_id_unique IF NOT EXISTS
FOR (m:Movie)
REQUIRE m.movieId IS UNIQUE;

CREATE CONSTRAINT genre_name_unique IF NOT EXISTS
FOR (g:Genre)
REQUIRE g.name IS UNIQUE;

// Additional index for movie title searches
CREATE INDEX movie_title_index IF NOT EXISTS
FOR (m:Movie)
ON (m.title);



// =====================================================
// Step 2: Import Users
// =====================================================

LOAD CSV WITH HEADERS
FROM 'file:///users.csv' AS row
CALL {
    WITH row
    MERGE (u:User {userId: toInteger(row.userId)})
    SET
        u.gender = row.gender,
        u.age = toInteger(row.age),
        u.occupation = toInteger(row.occupation)
} IN TRANSACTIONS OF 1000 ROWS;



// =====================================================
// Step 3: Import Movies
// =====================================================

LOAD CSV WITH HEADERS
FROM 'file:///movies.csv' AS row
CALL {
    WITH row
    MERGE (m:Movie {movieId: toInteger(row.movieId)})
    SET
        m.title = row.title,
        m.year = toInteger(
            substring(row.title, size(row.title) - 5, 4)
        )
} IN TRANSACTIONS OF 1000 ROWS;


// =====================================================
// Step 4: Import Genres and HAS_GENRE relationships
// =====================================================

LOAD CSV WITH HEADERS
FROM 'file:///movies.csv' AS row
CALL {
    WITH row
    MATCH (m:Movie {movieId: toInteger(row.movieId)})
    UNWIND split(row.genres, '|') AS genreName
    MERGE (g:Genre {name: genreName})
    MERGE (m)-[:HAS_GENRE]->(g)
} IN TRANSACTIONS OF 1000 ROWS;


// =====================================================
// Step 5: Import Ratings
// =====================================================

LOAD CSV WITH HEADERS
FROM 'file:///ratings.csv' AS row
CALL {
    WITH row
    MATCH (u:User {userId: toInteger(row.userId)})
    MATCH (m:Movie {movieId: toInteger(row.movieId)})
    MERGE (u)-[r:RATED]->(m)
    SET
        r.rating = toFloat(row.rating),
        r.timestamp = toInteger(row.timestamp)
} IN TRANSACTIONS OF 10000 ROWS;
