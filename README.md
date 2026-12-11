# RabbitMQ Headers Regex Exchange Type

This plugin adds an exchange type, `x-headers-regex`. It routes like the
headers exchange, except that string binding values are regular expressions
that the message header values must match.

For example, a binding with `team` set to `^[Tt]eam\d$` routes messages with a
`team` header of `Team3` or `team7`, but not `Team12`.

It is to the headers exchange what the topic exchange is to the direct exchange.

## Supported RabbitMQ Versions

| RabbitMQ series | Branch    | Releases           |
|-----------------|-----------|--------------------|
| 4.4.x           | `main`    | `v1.0.1`           |
| 3.13.x          | `v3.13.x` | `v1.0.1-3.13`      |

## Installation

Download the `.ez` file for your RabbitMQ series from the
[releases page](https://github.com/Eshley2/rabbitmq-headers-regex-exchange/releases)
and copy it into the node's [plugins directory](https://www.rabbitmq.com/docs/plugins#plugin-directories).
The RabbitMQ user must be able to read it.

To find out what the plugins directory is:

```bash
rabbitmq-plugins directories -s
```

Then enable the plugin:

```bash
rabbitmq-plugins enable rabbitmq_headers_regex_exchange
```

## Usage

Declare an exchange of type `"x-headers-regex"` and bind queues to it with
header arguments, the same way as with the headers exchange:

```java
channel.exchangeDeclare("teams", "x-headers-regex");

Map<String, Object> args = new HashMap<>();
args.put("x-match", "all");
args.put("team", "^[Tt]eam\\d$");
args.put("region", "^eu-");
channel.queueBind("eu-teams", "teams", "", args);
```

Binding arguments follow the headers exchange rules:

 * `x-match` is `all` (the default), `any`, `all-with-x` or `any-with-x`
 * A string value is a regular expression. Patterns are not anchored, so use `^` and `$` for a full match
 * A void value matches when the header is present
 * A value of any other type must be equal to the header value
 * Numeric and boolean header values are matched against patterns in their text form

Patterns use the [`re` module](https://www.erlang.org/doc/apps/stdlib/re.html) syntax.
A binding with an invalid pattern, or with a pattern larger than 512 bytes, is rejected.
Matching is bounded, so a pattern with excessive backtracking does not match
instead of blocking the channel.

Every message is matched against the patterns of all bindings of the exchange,
so routing cost grows with the number of bindings.

## Examples

Runnable examples are available in [Python](./examples/python/) and [Ruby](./examples/ruby/).

## Building from Source

The plugin is built inside a [rabbitmq-server](https://github.com/rabbitmq/rabbitmq-server)
checkout of the RabbitMQ series you target:

```bash
git clone --depth 1 --branch v4.4.x https://github.com/rabbitmq/rabbitmq-server.git
git clone https://github.com/Eshley2/rabbitmq-headers-regex-exchange.git \
    rabbitmq-server/deps/rabbitmq_headers_regex_exchange
cd rabbitmq-server/deps/rabbitmq_headers_regex_exchange

make dist DIST_AS_EZS=1                 # the .ez file ends up in plugins/
make tests RABBITMQ_VERSION=4.4.0       # runs the Common Test suite
```

`RABBITMQ_VERSION` is only needed with a shallow clone of rabbitmq-server: without
tags, the test broker has no proper version and refuses to load the plugin.

## License

Released under the [Mozilla Public License 2.0](./LICENSE), the same license as RabbitMQ.
