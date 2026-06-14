DB_HOST="http://admin:password@localhost:5984"
MUSIC_DB="music"

echo -e "\n--- Creating design document ---"

curl -X PUT "$DB_HOST/$MUSIC_DB/_design/random_selector" \
  -H "Content-Type: application/json" \
  -d '{
    "views": {
      "by_random": {
        "map": "function(doc) { if(doc.random){ emit(doc.random, doc.name); } }"
      }
    }
  }'

echo -e "\n--- First 5 artists sorted by name ---"

curl "$DB_HOST/$MUSIC_DB/_design/artists/_view/by_name?limit=5"

echo -e "\n--- Searching random artist ---"

randomKey="0.$RANDOM"

echo "Generated key: $randomKey"

curl "$DB_HOST/$MUSIC_DB/_design/random_selector/_view/by_random?startkey=$randomKey&limit=1"