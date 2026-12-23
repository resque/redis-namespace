redis-namespace
===============

Redis::Namespace provides an interface to a namespaced subset of your [redis][] keyspace (e.g., keys with a common beginning), and requires the [redis-rb][] gem.

```ruby
require 'redis-namespace'
# => true

redis_connection = Redis.new
# => #<Redis client v3.1.0 for redis://127.0.0.1:6379/0>
namespaced_redis = Redis::Namespace.new(:ns, redis: redis_connection)
# => #<Redis::Namespace v1.5.0 with client v3.1.0 for redis://127.0.0.1:6379/0/ns>

namespaced_redis.set('foo', 'bar') # redis_connection.set('ns:foo', 'bar')
# => "OK"

# Redis::Namespace automatically prepended our namespace to the key
# before sending it to our redis client.

namespaced_redis.get('foo')
# => "bar"
redis_connection.get('foo')
# => nil
redis_connection.get('ns:foo')
# => "bar"

namespaced_redis.del('foo')
# => 1
namespaced_redis.get('foo')
# => nil
redis_connection.get('ns:foo')
# => nil
```

Redis::Namespace also supports `Proc` as a namespace and will take the result string as namespace at runtime.

```ruby
redis_connection = Redis.new
namespaced_redis = Redis::Namespace.new(Proc.new { Tenant.current_tenant }, redis: redis_connection)
```

Installation
============

Redis::Namespace is packaged as the redis-namespace gem, and hosted on rubygems.org.

From the command line:

    $ gem install redis-namespace

Or in your Gemfile:

```ruby
gem 'redis-namespace'
```

Caveats
=======

`Redis::Namespace` provides a namespaced interface to `Redis` by keeping an internal registry of the method signatures in `Redis` provided by the [redis-rb][] gem; we keep track of which arguments need the namespace added, and which return values need the namespace removed.

Unknown Commands
----------------
If your version of this gem doesn't know about a particular command, it can't namespace it, so calling it raises `NoMethodError`. Before 2.0, unknown commands were passed to the underlying redis connection unmodified.

If you come across a command that is not yet supported, please open an issue on the [issue tracker][] or submit a pull-request.

Administrative Commands
-----------------------
The effects of some redis commands cannot be limited to a particular namespace (e.g., `FLUSHALL`, which truncates all databases in your redis server, regardless of keyspace), so `Redis::Namespace` doesn't respond to them. Send them on the redis connection itself, which is publicly exposed as `Redis::Namespace#redis`:

```ruby
namespaced.redis.flushall()
# => "OK"
```

Authors
=======

While there are many authors who have contributed to this project, the following have done so on an ongoing basis with at least 5 commits:

 - Chris Wanstrath (@defunkt)
 - Ryan Biesemeyer (@yaauie)
 - Steve Klabnik (@steveklabnik)
 - Terence Lee (@hone)
 - Eoin Coffey (@ecoffey)

[redis]: http://redis.io
[redis-rb]: https://github.com/redis/redis-rb
[issue tracker]: https://github.com/resque/redis-namespace/issues
