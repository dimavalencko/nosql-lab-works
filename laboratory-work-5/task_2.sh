NEO4J_HOST="http://localhost:7474"
CREDENTIALS="Authorization: Basic bmVvNGo6cGFzc3dvcmQ="

echo "=== Neo4j health check ==="
curl -s \
  -H "$CREDENTIALS" \
  "$NEO4J_HOST/db/neo4j/tx/commit" \
  -d '{"statements":[]}' | grep errors

echo -e "\n=== Adding author node ==="

curl -s \
  -X POST \
  -H "$CREDENTIALS" \
  -H "Content-Type: application/json" \
  "$NEO4J_HOST/db/neo4j/tx/commit" \
  -d '{
    "statements": [
      {
        "statement": "CREATE (a:Author {name: $authorName, genre: $authorGenre}) RETURN a",
        "parameters": {
          "authorName": "P.G. Wodehouse",
          "authorGenre": "British Humour"
        }
      }
    ]
  }'

echo -e "\n=== Creating book and linking it to author ==="

curl -s \
  -X POST \
  -H "$CREDENTIALS" \
  -H "Content-Type: application/json" \
  "$NEO4J_HOST/db/neo4j/tx/commit" \
  -d '{
    "statements": [
      {
        "statement": "MATCH (a:Author {name: \"P.G. Wodehouse\"}) CREATE (bk:Book {title: \"Jeeves Takes Charge\"}) CREATE (a)-[:WROTE]->(bk) RETURN a, bk"
      }
    ]
  }'

echo -e "\n=== Creating fulltext index ==="

curl -s \
  -X POST \
  -H "$CREDENTIALS" \
  -H "Content-Type: application/json" \
  "$NEO4J_HOST/db/neo4j/tx/commit" \
  -d '{
    "statements": [
      {
        "statement": "CREATE FULLTEXT INDEX booksIndex IF NOT EXISTS FOR (b:Book) ON EACH [b.title]"
      }
    ]
  }'

echo -e "\n=== Searching books by keyword ==="

curl -s \
  -X POST \
  -H "$CREDENTIALS" \
  -H "Content-Type: application/json" \
  "$NEO4J_HOST/db/neo4j/tx/commit" \
  -d '{
    "statements": [
      {
        "statement": "CALL db.index.fulltext.queryNodes(\"booksIndex\", \"Jeeves\") YIELD node, score RETURN node.title AS title, score"
      }
    ]
  }'