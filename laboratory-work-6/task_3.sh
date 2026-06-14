#!/bin/bash

DDB="aws dynamodb --endpoint-url http://dynamodb:8000 --region us-east-1"

export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test

echo "Reading sensor measurements..."

$DDB query \
  --table-name SensorData \
  --expression-attribute-values '{
    ":id":{"S":"sensor-1"},
    ":from":{"N":"0"},
    ":to":{"N":"9999999999"}
  }' \
  --key-condition-expression 'SensorId = :id AND CurrentTime BETWEEN :from AND :to' \
  --projection-expression 'CurrentTime, Temperature' \
  --limit 5

echo -e "\nSearching temperatures above 70..."

$DDB query \
  --table-name SensorData \
  --index-name TemperatureIndex \
  --expression-attribute-values '{
    ":id":{"S":"sensor-1"},
    ":limit":{"N":"70"}
  }' \
  --key-condition-expression 'SensorId = :id AND Temperature > :limit' \
  --limit 5