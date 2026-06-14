MATCH (m:Movie)-[:HAS_GENRE]->(g:Genre {name: 'Thriller'})
MATCH (u:User)-[r:RATED]->(m)
WITH m, g, avg(r.rating) AS avg_rating WHERE avg_rating > 4.0
RETURN m.title AS movie, g.name as genre, round(avg_rating, 2) AS average_rating;



MATCH (u:User)-[r:RATED {rating: 5.0}]->(m)
WITH u, count(r.rating) AS count WHERE count > 50
RETURN u.userId AS user_id, count AS rating_count;



MATCH (u:User)-[r:RATED ]->(m) WHERE u.userId IN [1, 2] AND r.rating >= 4.0
WITH m, avg(r.rating) as avg_r
RETURN m.title, avg_r AS avarage_users_rating;



MATCH (g:Genre)<-[:HAS_GENRE]-(m: Movie)<-[r: RATED]-(u: User) WHERE r.rating >= 4.0
WITH g, count(r.rating) AS count, avg(r.rating) AS avg_rating WHERE count > 5000
RETURN g.name AS genre, count AS rating_count, avg_rating;



MATCH (u: User {userId: 1})-[r: RATED]->(m:Movie) WHERE r.rating >= 4.0
MATCH (u_in_common:User)-[r_in_common:RATED]->(m) WHERE u_in_common <> u AND r_in_common.rating >= 4.0
WITH u, u_in_common, count(m) AS common_movies WHERE common_movies >= 10
MATCH (u_in_common)-[common_r:RATED]->(new_m:Movie)
WHERE common_r.rating >= 4.0 AND NOT (u)-[:RATED]->(new_m)
RETURN new_m.title AS title, avg(common_r.rating) AS avg_rating, count(u_in_common) AS users_rated_amount
ORDER BY users_rated_amount DESC, avg_rating DESC
LIMIT 10;



MATCH p = shortestPath((u1:User {userId: 1})-[:RATED*]-(u2:User {userId: 2}))
RETURN p;
