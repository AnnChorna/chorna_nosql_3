MATCH (n)-[r]-()
RETURN labels(n) AS labels, n.name AS genre, n.title AS books, n.userId AS user, count(r) AS degree
ORDER BY degree DESC
LIMIT 10