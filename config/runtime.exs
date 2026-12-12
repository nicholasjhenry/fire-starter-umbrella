import Config

# config/runtime.exs is executed for all environments, including
# during releases. It is executed after compilation and before the
# system starts, so it is typically used to load production configuration
# and secrets from environment variables or elsewhere. Do not define
# any compile-time configuration in here, as it won't be applied.
# The block below contains prod specific runtime configuration.
if config_env() == :prod do
  import EnvGuard

  # RELEASE_COMMAND is set by the release script, not by the operator.
  release_command? = System.get_env("RELEASE_COMMAND") == "eval"

  # Database configuration for RELEASE commands (migrations, seeds, etc.):
  # Migrations use prepared statements which is not compatible with PgBouncer's
  # transaction pooling mode. When release commands are executed (see fly.toml),
  # we use a direct database connection (DATABASE_RELEASE_URL) that bypasses
  # PgBouncer entirely. The :named prepare mode is required for migrations.
  #
  # Database configuration for NORMAL application runtime:
  # When the application is running, we use PgBouncer (DATABASE_URL) for
  # connection pooling. PgBouncer requires :unnamed prepared statements to work
  # correctly with its pooling mechanism.
  {database_url_env, prepare} =
    if release_command?,
      do: {"DATABASE_RELEASE_URL", :named},
      else: {"DATABASE_URL", :unnamed}

  # Every variable is read in one group, so a misconfigured deploy reports all
  # of its missing or invalid variables at once.
  #
  # SECRET_KEY_BASE signs/encrypts cookies and other secrets. A default value is
  # used in config/dev.exs and config/test.exs, but prod reads it from the
  # environment. Generate one with: mix phx.gen.secret
  env =
    group()
    |> has(:database_url, database_url_env, :string)
    |> may_have(:ecto_ipv6, "ECTO_IPV6", :boolean, false)
    |> may_have(:pool_size, "POOL_SIZE", :integer, 10, min: 1)
    |> has(:secret_key_base, "SECRET_KEY_BASE", :string, min_length: 64)
    |> has(:phx_host, "PHX_HOST", :string)
    |> may_have(:port, "PORT", :integer, 4000, min: 1, max: 65_535)
    |> may_have(:dns_cluster_query, "DNS_CLUSTER_QUERY", :string, nil)
    |> read!()

  config :fire_starter, FireStarter.Repo,
    url: env.database_url,
    prepare: prepare,
    # ssl: true,
    pool_size: env.pool_size,
    # For machines with several cores, consider starting multiple pools of `pool_size`
    # pool_count: 4,
    socket_options: if(env.ecto_ipv6, do: [:inet6], else: [])

  config :fire_starter_web, FireStarterWeb.Endpoint,
    url: [
      host: env.phx_host
    ],
    http: [
      # Enable IPv6 and bind on all interfaces.
      # Set it to  {0, 0, 0, 0, 0, 0, 0, 1} for local network only access.
      ip: {0, 0, 0, 0, 0, 0, 0, 0},
      port: env.port
    ],
    secret_key_base: env.secret_key_base

  # ## Using releases
  #
  # If you are doing OTP releases, you need to instruct Phoenix
  # to start each relevant endpoint:
  #
  config :fire_starter_web, FireStarterWeb.Endpoint, server: true
  #
  # Then you can assemble a release by calling `mix release`.
  # See `mix help release` for more information.

  # ## SSL Support
  #
  # To get SSL working, you will need to add the `https` key
  # to your endpoint configuration:
  #
  #     config :fire_starter_web, FireStarterWeb.Endpoint,
  #       https: [
  #         ...,
  #         port: 443,
  #         cipher_suite: :strong,
  #         keyfile: System.get_env("SOME_APP_SSL_KEY_PATH"),
  #         certfile: System.get_env("SOME_APP_SSL_CERT_PATH")
  #       ]
  #
  # The `cipher_suite` is set to `:strong` to support only the
  # latest and more secure SSL ciphers. This means old browsers
  # and clients may not be supported. You can set it to
  # `:compatible` for wider support.
  #
  # `:keyfile` and `:certfile` expect an absolute path to the key
  # and cert in disk or a relative path inside priv, for example
  # "priv/ssl/server.key". For all supported SSL configuration
  # options, see https://hexdocs.pm/plug/Plug.SSL.html#configure/1
  #
  # We also recommend setting `force_ssl` in your config/prod.exs,
  # ensuring no data is ever sent via http, always redirecting to https:
  #
  #     config :fire_starter_web, FireStarterWeb.Endpoint,
  #       force_ssl: [hsts: true]
  #
  # Check `Plug.SSL` for all available options in `force_ssl`.

  # ## Configuring the mailer
  #
  # In production you need to configure the mailer to use a different adapter.
  # Here is an example configuration for Mailgun:
  #
  #     config :fire_starter, FireStarter.Mailer,
  #       adapter: Swoosh.Adapters.Mailgun,
  #       api_key: System.get_env("MAILGUN_API_KEY"),
  #       domain: System.get_env("MAILGUN_DOMAIN")
  #
  # Most non-SMTP adapters require an API client. Swoosh supports Req, Hackney,
  # and Finch out-of-the-box. This configuration is typically done at
  # compile-time in your config/prod.exs:
  #
  #     config :swoosh, :api_client, Swoosh.ApiClient.Req
  #
  # See https://hexdocs.pm/swoosh/Swoosh.html#module-installation for details.

  config :fire_starter, :dns_cluster_query, env.dns_cluster_query
end
