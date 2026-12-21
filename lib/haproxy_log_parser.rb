require 'treetop'

require 'haproxy_log_parser/entry'
require 'haproxy_log_parser/error_entry'
require 'haproxy_log_parser/line'

module HAProxyLogParser
  VERSION = IO.read(File.join(File.dirname(__FILE__), '..', 'VERSION')).chomp.freeze

  # Exception for failures when parsing lines
  class ParseError < ::StandardError; end

  class << self
    # Returns an Entry or ErrorEntry object resulting from the given HAProxy
    # HTTP-format log +line+.
    #
    # @param line [String] a line from an HAProxy log
    # @return [Entry, ErrorEntry]
    # @raise [ParseError] if the line was not parsed successfully
    def parse(line)
      parser = LineParser.new
      result = parser.parse(line)

      unless result
        raise ParseError, parser.failure_reason
      end

      if result.suffix.respond_to?(:http_request)
        create_normal_entry(result)
      else
        create_error_entry(result)
      end
    end

    # Returns the given string un-escaped. See the "Logging > Non-printable
    # characters" section in HAProxy documentation.
    #
    # @param string [String] string to unescape
    # @return [String] an unescaped string
    def unescape(string)
      string.gsub(/#[[:xdigit:]]{2}/) do |match|
        match[1..-1].to_i(16).chr
      end
    end

    # Converts the value of an accept_date field to a Time object.
    #
    # @param string [String] value of an accept_date field
    # @return [Time]
    def parse_accept_date(string)
      parts = string.split(/[\/:.]/)
      Time.local(*parts.values_at(2, 1, 0, 3..6))
    end

    # Converts a captured cookie string to a Hash.
    #
    # @param string [String] a captured cookie string
    # @return [Hash{String => String}]
    #   a one-entry Hash with the cookie name and value, or an empty Hash if no
    #   cookie was captured
    def decode_captured_cookie(string)
      if string == '-'
        {}
      else
        key, value = string.split('=', 2)
        {unescape(key) => unescape(value)}
      end
    end

    # Converts a captured headers string to an Array.
    #
    # @param string [String] a captured headers section
    # @return [Array<String>] array of captured header values
    def decode_captured_headers(string)
      string.split('|', -1).map! { |header| unescape(header) }
    end

    private

    # @param result [Treetop::Runtime::SyntaxNode]
    # @return [Hash{Symbol => Object}]
    def create_initial_attributes(result)
      {
        client_ip: result.client_ip.text_value,
        client_port: result.client_port.text_value.to_i,
        accept_date: parse_accept_date(result.accept_date.text_value),
      }
    end

    # @param result [Treetop::Runtime::SyntaxNode]
    # @return [Entry]
    def create_normal_entry(result)
      attributes = create_initial_attributes(result)
      suffix = result.suffix

      %i(
        frontend_name
        backend_name server_name termination_state
      ).each do |field|
        attributes[field] = suffix.send(field).text_value
      end
      attributes[:ssl?] = suffix.transport_mode.text_value == '~'

      %i(
        tq tw tc tr tt status_code bytes_read
        actconn feconn beconn srv_conn retries srv_queue backend_queue
      ).each do |field|
        attributes[field] = suffix.send(field).text_value.to_i
      end

      %i(captured_request_cookie captured_response_cookie).each do |field|
        cookie = decode_captured_cookie(suffix.send(field).text_value)
        attributes[field] = cookie
      end

      %i(captured_request_headers captured_response_headers).each do |field|
        if suffix.send(field).respond_to?(:headers)
          headers = decode_captured_headers(
            suffix.send(field).headers.text_value
          )
        else
          headers = []
        end
        attributes[field] = headers
      end

      attributes[:http_request] = unescape(suffix.http_request.text_value)
      Entry.new(**attributes)
    end

    # @param result [Treetop::Runtime::SyntaxNode]
    # @return [ErrorEntry]
    def create_error_entry(result)
      attributes = create_initial_attributes(result)

      %i(frontend_name bind_name message).each do |field|
        attributes[field] = result.suffix.send(field).text_value
      end

      ErrorEntry.new(**attributes)
    end
  end
end
