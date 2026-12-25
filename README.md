# MovieLens 1M — Graph Recommendation System

## Project Overview

This project implements a graph-based recommendation system using the MovieLens 1M dataset and Neo4j.

The goal is to design a graph data model, import movie rating data, implement Cypher queries of increasing complexity, identify super-nodes, and compare graph databases with relational databases.

**Dataset:** MovieLens 1M  
**Database:** Neo4j 5.18 Community  
**Extensions:** APOC 5.18.0, Graph Data Science 2.6.9  
**Environment:** Docker Compose

## Repository Structure

```text
HW_nosql_3/
├── docker-compose.yml
├── convert.py
├── .gitignore
├── import/
│   ├── movies.csv
│   ├── users.csv
│   └── ratings.csv
├── queries/
│   ├── part2_load.cypher
│   ├── part3.cypher
│   └── part4_supernodes.cypher
└── README.md
```

## Part 1 — Graph Schema Design

### 1.1. Graph Model

The graph consists of three node types and two relationship types.

**Nodes:**

- `User` — represents a user of the platform.
- `Movie` — represents a movie.
- `Genre` — represents a movie genre.

**Relationships:**

- `RATED` — connects a user to a movie and stores the rating and timestamp.
- `HAS_GENRE` — connects a movie to its genre.

### 1.2. Node and Relationship Properties

| Element | Properties |
|---|---|
| User | userId, gender, age, occupation |
| Movie | movieId, title, year |
| Genre | name |
| RATED | rating, timestamp |
| HAS_GENRE | No additional properties |

### 1.3. Graph Schema Diagram

```text
(User {
    userId,
    gender,
    age,
    occupation
})
       |
       | RATED {
       |   rating,
       |   timestamp
       | }
       v
(Movie {
    movieId,
    title,
    year
})
       |
       | HAS_GENRE
       v
(Genre {
    name
})
```

### 1.4. Design Decisions

**1. Which entities are represented as nodes and which as relationships?**

Users, movies, and genres are represented as nodes because they are independent entities with their own properties and can participate in multiple relationships.

Ratings are represented as relationships between users and movies because a rating describes a specific interaction between these two entities. The rating value and timestamp are stored directly on the `RATED` relationship.

**2. Why is a user rating represented as a relationship rather than a separate Rating node?**

The relationship model is more compact and natural for this dataset. Each rating directly connects one user with one movie and contains two properties: `rating` and `timestamp`.

A separate `Rating` node would introduce additional nodes and relationships without providing significant benefits for the queries required in this project. However, a separate node could be justified if ratings themselves needed to participate in other relationships or have a complex lifecycle.

**3. Why are genres represented as separate nodes rather than properties of Movie?**

Genres are represented as separate nodes because the same genre can be associated with many movies.

This model avoids duplicating genre information and makes it easier to find movies by genre, calculate average ratings by genre, and explore relationships between movies sharing the same genre.

---

## Part 2 — Data Import

The MovieLens 1M dataset was prepared and imported into Neo4j using CSV files and Cypher queries.

The original dataset files were converted into CSV format using the `convert.py` script.

The import process used:

- `LOAD CSV WITH HEADERS` to read source data.
- `MERGE` to create or match nodes and avoid duplicate entities.
- `CREATE` to create rating and genre relationships.
- Constraints to enforce uniqueness of user IDs, movie IDs, and genre names.
- An index on the movie title property to support lookup operations.

### 2.1. Database Statistics

After the import process, the following results were verified:

| Element | Imported count |
|---|---:|
| User nodes | 6,040 |
| Movie nodes | 3,883 |
| Genre nodes | 18 |
| RATED relationships | 1,000,209 |
| HAS_GENRE relationships | 6,408 |

The validation queries confirmed that all imported movies have genre relationships.

The database constraints and indexes were also checked using `SHOW CONSTRAINTS` and `SHOW INDEXES`.

---

## Part 3 — Cypher Queries

Six Cypher queries were implemented and executed to demonstrate graph querying and recommendation scenarios.

### Query 1 — Filter movies by genre and release year

Find movies belonging to a selected genre and released in a specified year.

This query demonstrates filtering nodes through their relationships and retrieving movie properties.

### Query 2 — Top-rated movies with a minimum rating count

Identify highly rated movies while applying a minimum number of ratings to avoid recommendations based on insufficient data.

The query calculates average ratings and rating counts, then sorts the results by rating.

### Query 3 — Analyze genre preferences

Aggregate movie ratings by genre and calculate the number of ratings and average rating for each genre.

This query demonstrates relationship traversal, aggregation, and sorting.

### Query 4 — Find users with similar movie preferences

Identify users who have rated a common set of movies.

The query explores connections between users through movies and helps identify potential similarities in user preferences.

### Query 5 — Recommend movies based on similar users

Generate movie recommendations using users with overlapping rating patterns.

Movies already rated by the target user are excluded from the recommendations. The results are ranked using recommendation frequency and average rating.

### Query 6 — Find short paths between users through movies

Explore connections between users through shared movie ratings.

This query demonstrates graph traversal and the identification of users connected through common movie preferences.

---

## Part 4 — Super-node Analysis

Super-nodes are nodes with an unusually high number of relationships. They can significantly affect graph traversal performance and query execution time.

In this project, the degree distribution of `User` and `Movie` nodes was analyzed using the `RATED` relationship.

### 4.1. Movie Rating Distribution

The analysis identified movies with the highest number of ratings.

The movie with the highest rating count was:

| Movie | Movie ID | Ratings count |
|---|---:|---:|
| American Beauty (1999) | 2858 | 3,428 |

Other highly connected movies included Star Wars: Episode IV, Star Wars: Episode V, Star Wars: Episode VI, Jurassic Park, and Saving Private Ryan.

### 4.2. User Rating Distribution

The analysis also identified users with the highest number of ratings.

The most active user in the analyzed dataset was:

| User ID | Ratings count |
|---|---:|
| 4169 | 2,314 |

### 4.3. Degree Distribution

The degree distribution was calculated for both node types.

| Node type | Average degree | Minimum degree | Maximum degree |
|---|---:|---:|---:|
| User | 165.60 | 20 | 2,314 |
| Movie | 257.59 | 0 | 3,428 |

The results demonstrate that relationship distribution is not uniform. Some movies and users have significantly more connections than the average.

### 4.4. Denormalization

To simplify access to rating statistics, the number of ratings was stored as an additional `ratingsCount` property on each Movie node.

The denormalized property was validated against the actual number of incoming `RATED` relationships.

For example, the movie `American Beauty (1999)` had a stored `ratingsCount` value of 3,428, matching the relationship count.

This approach can reduce the need to calculate relationship counts repeatedly. However, the property must be maintained whenever rating relationships are added or removed.

---

## Part 5 — Graph Data Science (Optional)

The Graph Data Science extension was available in the Neo4j environment.

This section was optional and was not implemented as part of the completed mandatory tasks.

Potential applications include:

- PageRank for identifying influential nodes.
- Louvain for community detection.
- Dijkstra for shortest-path analysis.

---

## Part 6 — Graph Database vs. Relational Database

The MovieLens 1M dataset can be represented using both a relational database and a graph database.

### 6.1. Relational Approach

In a relational database such as PostgreSQL, the data would be organized into Users, Movies, Genres, MovieGenres, and Ratings tables.

Relationships between entities would be maintained using primary keys and foreign keys. Queries involving multiple entities would rely on JOIN operations.

This approach is well suited for structured data, aggregations, reporting, and transactional workloads.

### 6.2. Graph Approach (Neo4j)

In this project, the data is represented using:

- User nodes
- Movie nodes
- Genre nodes
- RATED relationships between users and movies
- HAS_GENRE relationships between movies and genres

Rating values and timestamps are stored as relationship properties.

This model makes relationships explicit and allows queries to traverse the graph directly.

### 6.3. Comparison

| Aspect | Relational DB | Neo4j |
|---|---|---|
| Data model | Tables and foreign keys | Nodes and relationships |
| Simple filtering | Efficient | Efficient |
| Aggregations | Well suited | Supported |
| Multi-hop traversal | JOIN operations | Graph traversal |
| Recommendations | Multiple JOINs | Natural graph patterns |
| Relationship analysis | More complex SQL | Cypher |
| Schema flexibility | More structured | More flexible |

### 6.4. Conclusion

Neo4j is particularly suitable for recommendation scenarios where relationships between users, movies, and genres are central to the analysis.

In this project, graph traversal allowed us to identify users with similar rating patterns and generate recommendations based on their preferences.

A relational database would also be a valid solution for this dataset, especially for structured reporting, aggregations, and traditional analytical queries.

The choice of database should therefore depend on the workload rather than assuming that one model is universally faster or better.

For this recommendation use case, Neo4j provides a natural representation of relationships and a convenient way to explore connected data.

---

## Final Conclusions

This project demonstrated how a graph database can be used to model and analyze connected data in a movie recommendation scenario.

The MovieLens 1M dataset was successfully imported into Neo4j, resulting in 6,040 users, 3,883 movies, 18 genres, and more than one million rating relationships.

The implemented Cypher queries demonstrated filtering, aggregation, relationship traversal, user similarity analysis, and recommendation generation.

The super-node analysis revealed significant differences in node connectivity and demonstrated how denormalization can simplify access to frequently used statistics.

Overall, the project provided practical experience in graph data modeling, Cypher querying, database optimization considerations, and the application of graph databases to recommendation systems.