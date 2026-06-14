#!/bin/bash

DDB="aws dynamodb --endpoint-url http://dynamodb:8000 --region us-east-1"

export AWS_ACCESS_KEY_ID=test_key
export AWS_SECRET_ACCESS_KEY=test_secret

echo -e "\n=== Creating Cart table ==="

$DDB create-table \
  --table-name Cart \
  --attribute-definitions AttributeName=ProductName,AttributeType=S \
  --key-schema AttributeName=ProductName,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=1,WriteCapacityUnits=1

echo -e "\n=== Existing tables ==="
$DDB list-tables

echo -e "\n=== Inserting item ==="

$DDB put-item \
  --table-name Cart \
  --item '{"ProductName":{"S":"Toy Robot"}}'

echo -e "\n=== Reading all records ==="
$DDB scan --table-name Cart

echo -e "\n=== Searching single record ==="

$DDB get-item \
  --table-name Cart \
  --key '{"ProductName":{"S":"Toy Robot"}}'

echo -e "\n=== Removing record ==="

$DDB delete-item \
  --table-name Cart \
  --key '{"ProductName":{"S":"Toy Robot"}}'

echo -e "\n=== Creating Library table ==="

$DDB create-table \
  --table-name Library \
  --attribute-definitions \
      AttributeName=BookTitle,AttributeType=S \
      AttributeName=YearPublished,AttributeType=N \
  --key-schema \
      AttributeName=BookTitle,KeyType=HASH \
      AttributeName=YearPublished,KeyType=RANGE \
  --provisioned-throughput ReadCapacityUnits=1,WriteCapacityUnits=1

echo -e "\n=== Adding books ==="

$DDB put-item \
  --table-name Library \
  --item '{"BookTitle":{"S":"War and Peace"},"YearPublished":{"N":"1985"},"ISBN":{"N":"10001"}}'

$DDB put-item \
  --table-name Library \
  --item '{"BookTitle":{"S":"War and Peace"},"YearPublished":{"N":"2015"},"ISBN":{"N":"10002"}}'

echo -e "\n=== Query books published after 2000 ==="

$DDB query \
  --table-name Library \
  --expression-attribute-values '{
      ":book":{"S":"War and Peace"},
      ":year":{"N":"2000"}
  }' \
  --key-condition-expression 'BookTitle = :book AND YearPublished > :year'

echo -e "\n=== Creating Metrics table ==="

$DDB create-table \
  --cli-input-json file:///scripts/sensor_data_table.json