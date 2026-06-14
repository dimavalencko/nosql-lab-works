import redis
import time
import uuid
import sys

try:
    cache = redis.Redis(
        host="nosql_lab_redis",
        port=6379,
        decode_responses=True
    )
    cache.ping()
    print("Redis connection established")
except Exception as err:
    print(f"Connection failed: {err}")
    sys.exit(1)

SESSION_TTL = 10

def create_session(user):
    session_id = uuid.uuid4().hex
    cache.set(
        f"auth:{session_id}",
        user,
        ex=SESSION_TTL
    )

    print(f"Authorized: {user}")
    print(f"Session ID: {session_id}")
    return session_id


def session_exists(session_id):
    key = f"auth:{session_id}"
    user = cache.get(key)

    if user is None:
        print("Session not found")
        return False

    cache.expire(key, SESSION_TTL)
    print(f"Active session for {user}")
    return True


def append_product(session_id, product):
    if not session_exists(session_id):
        return

    user = cache.get(f"auth:{session_id}")
    basket = f"basket:{user}"

    cache.rpush(basket, product)
    print(f"Product '{product}' added")


session = create_session("jdoe")

session_exists(session)

append_product(session, "Apple")
append_product(session, "Banana")

owner = cache.get(f"auth:{session}")
cart = cache.lrange(f"basket:{owner}", 0, -1)

print(f"Basket contents: {cart}")

print("\nWaiting for expiration...")
time.sleep(11)

session_exists(session)
append_product(session, "Orange")