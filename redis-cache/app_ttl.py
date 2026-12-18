import time
import redis

r = redis.Redis(host="rdcache", password="secret", decode_responses=True)

def from_database():
    time.sleep(2)  # a slow query, slow on purpose
    with open("price.txt") as f:
        return f.read().strip()

def get_price():
    price = r.get("price")
    if price is not None:
        return price + " (from Redis)"
    price = from_database()
    r.set("price", price, ex=60)
    return price + " (from the database)"

start = time.time()
print("Price:", get_price())
print(f"Took {(time.time() - start) * 1000:.0f} ms")
