module HAProxyLogParser
  # An instance of this class represents a connection error line of an HAProxy
  # log. See the "Logging > Log formats > Error log format" section in
  # HAProxy's configuration.txt for documentation of fields.
  #
  # @!attribute [r] client_ip
  #   @return [String]
  # @!attribute [r] client_port
  #   @return [Integer]
  # @!attribute [r] accept_date
  #   @return [Time]
  # @!attribute [r] frontend_name
  #   @return [String]
  # @!attribute [r] bind_name
  #   @return [String]
  # @!attribute [r] message
  #   @return [String]
  ErrorEntry = Data.define(
    :client_ip,
    :client_port,
    :accept_date,
    :frontend_name,
    :bind_name,
    :message,
  )
end
