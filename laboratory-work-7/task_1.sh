#!/bin/bash

echo "Redis startup check..."
sleep 3

REDIS_HOST="nosql_lab_redis"
REDIS_PORT=6379
REDIS="redis-cli -h $REDIS_HOST -p $REDIS_PORT"

echo -e "\n=== Strings ==="
$REDIS SET profile:1:username "Alice"
$REDIS GET profile:1:username
$REDIS INCR profile:1:counter
$REDIS INCRBY profile:1:counter 5
echo "Current counter:"
$REDIS GET profile:1:counter

echo -e "\n=== Lists ==="
$REDIS RPUSH user:1:events "login"
$REDIS RPUSH user:1:events "browse"
$REDIS RPUSH user:1:events "logout"

echo "Stored events:"
$REDIS LRANGE user:1:events 0 -1

echo "Removing latest event:"
$REDIS RPOP user:1:events

echo -e "\n=== Sets ==="
$REDIS SADD visitors:index "192.168.1.1"
$REDIS SADD visitors:index "192.168.1.2"
$REDIS SADD visitors:index "192.168.1.1"

echo "Visitor addresses:"
$REDIS SMEMBERS visitors:index

echo -e "\n=== Hashes ==="
$REDIS HSET customer:100 username "Bob" age "30" email "bob@example.com"

echo "Customer data:"
$REDIS HGETALL customer:100

echo "Customer email:"
$REDIS HGET customer:100 email

echo -e "\n=== Sorted Sets ==="
$REDIS ZADD ranking 100 "PlayerA"
$REDIS ZADD ranking 200 "PlayerB"
$REDIS ZADD ranking 150 "PlayerC"

echo "Leaderboard:"
$REDIS ZREVRANGE ranking 0 2 WITHSCORES