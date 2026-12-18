module HAProxyLogParser
  # An instance of this class represents a line/entry of an HAProxy log in the
  # HTTP format. See the "Logging > Log formats > HTTP log format" section in
  # HAProxy's configuration.txt for documentation of fields/attributes.
  #
  # @!attribute [r] client_ip
  #   @return [String]
  # @!attribute [r] client_port
  #   @return [Integer]
  # @!attribute [r] accept_date
  #   @return [Time]
  # @!attribute [r] frontend_name
  #   @return [String]
  # @!attribute [r] transport_mode
  #   @return [String]
  #     '~' if SSL, '' otherwise (HAProxy 1.5 adds a '~' suffix to the frontend
  #     name if request went through SSL)
  # @!attribute [r] backend_name
  #   @return [String]
  # @!attribute [r] server_name
  #   @return [String]
  # @!attribute [r] tq
  #   @return [Integer]
  # @!attribute [r] tw
  #   @return [Integer]
  # @!attribute [r] tc
  #   @return [Integer]
  # @!attribute [r] tr
  #   @return [Integer]
  # @!attribute [r] tt
  #   @return [Integer]
  # @!attribute [r] status_code
  #   @return [Integer]
  # @!attribute [r] bytes_read
  #   @return [Integer]
  # @!attribute [r] captured_request_cookie
  #   @return [Hash{String => String}]
  # @!attribute [r] captured_response_cookie
  #   @return [Hash{String => String}]
  # @!attribute [r] termination_state
  #   @return [String]
  # @!attribute [r] actconn
  #   @return [Integer]
  # @!attribute [r] feconn
  #   @return [Integer]
  # @!attribute [r] beconn
  #   @return [Integer]
  # @!attribute [r] srv_conn
  #   @return [Integer]
  # @!attribute [r] retries
  #   @return [Integer]
  # @!attribute [r] srv_queue
  #   @return [Integer]
  # @!attribute [r] backend_queue
  #   @return [Integer]
  # @!attribute [r] captured_request_headers
  #   @return [Array<String>]
  # @!attribute [r] captured_response_headers
  #   @return [Array<String>]
  # @!attribute [r] http_request
  #   @return [String]
  Entry = Data.define(
    :client_ip,
    :client_port,
    :accept_date,
    :frontend_name,
    :transport_mode,
    :backend_name,
    :server_name,
    :tq,
    :tw,
    :tc,
    :tr,
    :tt,
    :status_code,
    :bytes_read,
    :captured_request_cookie,
    :captured_response_cookie,
    :termination_state,
    :actconn,
    :feconn,
    :beconn,
    :srv_conn,
    :retries,
    :srv_queue,
    :backend_queue,
    :captured_request_headers,
    :captured_response_headers,
    :http_request,
  ) do
    # return [Boolean] true if and only if request was SSL
    def ssl?
      transport_mode == '~'
    end
  end
end
