SERVER_URL="http://admin:password@localhost:6000"
DATABASE="playlist"

curl -X PUT "$SERVER_URL/$DATABASE"

artistResponse=$(curl -s -X POST "$SERVER_URL/$DATABASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "The Beatles",
    "albums": [
      {
        "title": "Help!",
        "year": 1965
      },
      {
        "title": "Sgt. Pepper'\''s Lonely Hearts Club Band",
        "year": 1967
      },
      {
        "title": "Abbey Road",
        "year": 1969
      }
    ]
  }')

echo "$artistResponse"

documentId=$(echo "$artistResponse" | grep -o '"id":"[^"]*' | cut -d '"' -f4)

currentDocument=$(curl -s "$SERVER_URL/$DATABASE/$documentId")

updatedDocument=$(echo "$currentDocument" | \
  sed 's/"name":"The Beatles"/"name":"The Beatles Updated"/')

curl -X PUT "$SERVER_URL/$DATABASE/$documentId" \
  -H "Content-Type: application/json" \
  -d "$updatedDocument"

echo -e "\n--- Document with custom id ---"

curl -X PUT "$SERVER_URL/$DATABASE/beatles_custom" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Custom Artist"
  }'

echo -e "\n--- Temporary database ---"

curl -X PUT "$SERVER_URL/test_database"
curl -X DELETE "$SERVER_URL/test_database"

echo -e "\n--- Working with attachments ---"

curl -X PUT "$SERVER_URL/$DATABASE/attachment_doc" \
  -H "Content-Type: application/json" \
  -d '{
    "description": "Attachment example"
  }'

attachmentRev=$(curl -s "$SERVER_URL/$DATABASE/attachment_doc" | \
  grep -o '"_rev":"[^"]*' | cut -d '"' -f4)

echo "Attachment content for CouchDB example" > note.txt

curl -X PUT "$SERVER_URL/$DATABASE/attachment_doc/note.txt?rev=$attachmentRev" \
  -H "Content-Type: text/plain" \
  --data-binary @note.txt

echo -e "\n--- Download attachment ---"

curl "$SERVER_URL/$DATABASE/attachment_doc/note.txt"