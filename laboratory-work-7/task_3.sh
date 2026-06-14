#!/bin/bash

REDIS_HOST="nosql_lab_redis"
REDIS_PORT=6379
REDIS="redis-cli -h $REDIS_HOST -p $REDIS_PORT"

echo -e "\n=== Transaction Demo ==="

$REDIS MSET account:john 1000 account:mary 0

echo "Balances before transfer:"
$REDIS MGET account:john account:mary

echo "Moving 100 units..."

cat <<EOF | $REDIS
MULTI
DECRBY account:john 100
INCRBY account:mary 100
EXEC
EOF

echo "Balances after transfer:"
$REDIS MGET account:john account:mary

echo -e "\n=== Persistence Settings ==="

echo "Append Only File:"
$REDIS CONFIG GET appendonly

echo "Snapshot rules:"
$REDIS CONFIG GET save

echo "Creating background snapshot..."
$REDIS BGSAVE
echo "Snapshot request sent."

echo -e "\n=== Expiration Example ==="

$REDIS SET cache:test "temporary value" EX 2

echo "Current value:"
$REDIS GET cache:test

echo "Waiting..."
sleep 3

echo "Value after expiration:"
$REDIS GET cache:test

echo -e "\nScript finished successfully."