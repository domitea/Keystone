require "net/http"
require "json"

module Mikrotik
  class Error < StandardError; end
  class ConnectionError < Error; end
  class AuthError < Error; end

  class Client
    def initialize(host:, username:, password:, ssl: true, verify_ssl: false, port: nil)
      @host = host
      @username = username
      @password = password
      @ssl = ssl
      @verify_ssl = verify_ssl
      @port = port || (ssl ? 443 : 80)
    end

    # GET request to RouterOS REST API
    def get(path)
      uri = build_uri(path)
      http = build_http(uri)

      request = Net::HTTP::Get.new(uri)
      request.basic_auth(@username, @password)

      response = http.request(request)

      case response.code.to_i
      when 200
        JSON.parse(response.body)
      when 401
        raise AuthError, "Authentication failed for #{@host}"
      else
        raise Error, "HTTP #{response.code}: #{response.body.truncate(200)}"
      end
    rescue Errno::ECONNREFUSED, Errno::ETIMEDOUT, SocketError => e
      raise ConnectionError, "Cannot connect to #{@host}:#{@port} - #{e.message}"
    end

    # --- Convenience methods ---

    def system_info
      get("/rest/system/resource")
    end

    def identity
      data = get("/rest/system/identity")
      return nil if data.nil? || data.empty?
      data.is_a?(Array) ? data.first&.dig("name") : data
    end

    def interfaces
      get("/rest/interface")
    end

    def ip_addresses
      get("/rest/ip/address")
    end

    def wireless_interfaces
      get("/rest/interface/wireless")
    end

    def bridge_interfaces
      get("/rest/interface/bridge")
    end

    def routes
      get("/rest/ip/route")
    end

    def firewall_filters
      get("/rest/ip/firewall/filter")
    end

    def firewall_nat
      get("/rest/ip/firewall/nat")
    end

    def dhcp_leases
      get("/rest/ip/dhcp-server/lease")
    end

    def wireguard_interfaces
      get("/rest/interface/wireguard")
    end

    def wireguard_peers
      get("/rest/interface/wireguard/peers")
    end

    private

    def build_uri(path)
      scheme = @ssl ? "https" : "http"
      URI("#{scheme}://#{@host}:#{@port}#{path}")
    end

    def build_http(uri)
      http = Net::HTTP.new(uri.host, uri.port)
      if @ssl
        http.use_ssl = true
        http.verify_mode = @verify_ssl ? OpenSSL::SSL::VERIFY_PEER : OpenSSL::SSL::VERIFY_NONE
      end
      http.open_timeout = 5
      http.read_timeout = 10
      http
    end
  end
end
