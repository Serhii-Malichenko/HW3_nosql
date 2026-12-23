# MovieLens 1M — Graph Recommendation System

## Project Overview

This project implements a graph-based recommendation system using the MovieLens 1M dataset and Neo4j.

The goal is to design a graph data model, import real-world movie rating data, implement Cypher queries of increasing complexity, identify super-nodes, and compare graph databases with relational databases.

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
│   ├── part4_supernodes.cypher
│   └── part5_gds.cypher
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

*To be completed after implementing and validating the import process.*

## Part 3 — Cypher Queries

*To be completed after implementing and testing all six queries.*

## Part 4 — Super-node Analysis

*To be completed after identifying and analyzing super-nodes.*

## Part 5 — Graph Data Science (Optional)

*Optional section: PageRank, Louvain, and Dijkstra.*

## Part 6 — Graph Database vs. Relational Database

*To be completed after the practical analysis.*

## Final Conclusions

*To be completed after all mandatory tasks have been implemented and verified.*


## 7. Graph Database vs Relational Database

The MovieLens 1M dataset can be represented using both
a relational database and a graph database.

### Relational approach

In a relational database such as PostgreSQL, the data
would be organized into Users, Movies, Genres,
MovieGenres, and Ratings tables.

Relationships between entities would be maintained
using primary keys and foreign keys. Queries involving
multiple entities would rely on JOIN operations.

This approach is well suited for structured data,
aggregations, reporting, and transactional workloads.

### Graph approach (Neo4j)

In this project, the data is represented using:

- User nodes
- Movie nodes
- Genre nodes
- RATED relationships between users and movies
- HAS_GENRE relationships between movies and genres

Rating values and timestamps are stored as relationship
properties.

This model makes relationships explicit and allows
queries to traverse the graph directly.

### Comparison

| Aspect | Relational DB | Neo4j |
|---|---|---|
| Data model | Tables and foreign keys | Nodes and relationships |
| Simple filtering | Efficient | Efficient |
| Aggregations | Well suited | Supported |
| Multi-hop traversal | JOIN operations | Graph traversal |
| Recommendations | Multiple JOINs | Natural graph patterns |
| Relationship analysis | More complex SQL | Cypher |
| Schema flexibility | More structured | More flexible |

### Conclusion

Neo4j is particularly suitable for recommendation
scenarios where relationships between users, movies,
and genres are central to the analysis.

In this project, graph traversal allowed us to identify
users with similar rating patterns and generate
recommendations based on their preferences.

A relational database would also be a valid solution
for this dataset, especially for structured reporting,
aggregations, and traditional analytical queries.

The choice of database should therefore depend on
the workload rather than assuming that one model
is universally faster or better.

For this recommendation use case, Neo4j provides
a natural representation of relationships and
a convenient way to explore connected data.
