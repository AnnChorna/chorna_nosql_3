MATCH (m1:Movie)<-[r1:RATED]-(u:User)-[r2:RATED]->(m2:Movie)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND elementId(m1) < elementId(m2)
WITH m1, m2, count(u) AS weight
WHERE size([(m1)<-[:RATED]-() | 1]) > 20
  AND size([(m2)<-[:RATED]-() | 1]) > 20
WITH m1, m2, weight
ORDER BY weight DESC
LIMIT 50000
MERGE (m1)-[co:CO_RATED]-(m2)
SET co.weight = weight;

CALL gds.graph.project(
  'movieGraph',
  'Movie',
  'CO_RATED',
   {
    relationshipProperties: ['weight'],
    memory: '2GB'
  }
)
YIELD graphName, nodeCount, relationshipCount;

CALL gds.pageRank.stream('movieGraph', {
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS movie, score
RETURN movie.title AS movie,
       score
ORDER BY score DESC
LIMIT 20;

CALL gds.graph.drop('movieGraph');
MATCH ()-[co:CO_RATED]-() DELETE co;











MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND elementId(u1) < elementId(u2)

WITH u1, u2, count(DISTINCT m) AS weight
WHERE weight >= 20

MERGE (u1)-[sim:SIMILAR]-(u2)
SET sim.weight = weight;

CALL gds.graph.project(
  'userSimilarity',
  'User',
  'SIMILAR',
   {
    relationshipProperties: ['weight'],
    memory: '2GB'
  }
)
YIELD graphName, nodeCount, relationshipCount;

CALL gds.louvain.write(
  'userSimilarity',
  {
    relationshipWeightProperty: 'weight',
    writeProperty: 'communityId'
  }
)
YIELD communityCount, modularity;

MATCH (u:User)-[r:RATED]->(m:Movie)-[:HAS_GENRE]->(g:Genre)
WHERE r.rating >= 3

WITH u.communityId AS community,
     g.name AS genre,
     count(*) AS genre_score

ORDER BY community, genre_score DESC

WITH community,
     collect(genre)[0..3] AS top_genres

MATCH (u:User)
WHERE u.communityId = community

RETURN community,
       count(u) AS users_count,
       top_genres
ORDER BY users_count DESC
LIMIT 10;

CALL gds.graph.drop('userSimilarity');
MATCH ()-[sim:SIMILAR]-() DELETE sim;






MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND elementId(u1) < elementId(u2)

WITH u1, u2, count(DISTINCT m) AS weight
WHERE weight >= 20

MERGE (u1)-[sim:SIMILAR]-(u2)
SET sim.weight = weight;

CALL gds.graph.project(
  'userSimilarity',
  'User',
  'SIMILAR',
   {
    relationshipProperties: ['weight'],
    memory: '2GB'
  }
)
YIELD graphName, nodeCount, relationshipCount;

MATCH (source:User {userId: 1})
MATCH (target:User {userId: 35})
CALL
  gds.shortestPath.dijkstra.stream(
    'userSimilarity',
    {
      sourceNode: source,
      targetNode: target,
      relationshipWeightProperty: 'weight'
    }
  )
  YIELD nodeIds, totalCost
RETURN
  totalCost,
  size(nodeIds) - 2 AS intermediate_nodes,
  [nodeId IN nodeIds | gds.util.asNode(nodeId).userId] AS route;

CALL gds.graph.drop('userGraph');