PROJECT = rabbitmq_headers_regex_exchange
PROJECT_DESCRIPTION = RabbitMQ Headers Regex Exchange

define PROJECT_APP_EXTRA_KEYS
	{broker_version_requirements, ["3.13.0"]}
endef

DEPS = rabbit_common rabbit
TEST_DEPS = rabbitmq_ct_helpers rabbitmq_ct_client_helpers amqp_client

DEP_EARLY_PLUGINS = rabbit_common/mk/rabbitmq-early-plugin.mk
DEP_PLUGINS = rabbit_common/mk/rabbitmq-plugin.mk

# This plugin is built from inside a rabbitmq-server checkout,
# cloned into deps/rabbitmq_headers_regex_exchange (see README).
include ../../rabbitmq-components.mk
include ../../erlang.mk
