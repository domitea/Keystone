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

    # --- HTTP methods ---

    def get(path)
      request_json(Net::HTTP::Get.new(build_uri(path)))
    end

    def put(path, data = {})
      req = Net::HTTP::Put.new(build_uri(path))
      req.body = data.to_json
      req.content_type = "application/json"
      request_json(req)
    end

    def patch(path, data = {})
      req = Net::HTTP::Patch.new(build_uri(path))
      req.body = data.to_json
      req.content_type = "application/json"
      request_json(req)
    end

    def delete(path)
      req = Net::HTTP::Delete.new(build_uri(path))
      request_json(req)
    end

    # --- Read methods ---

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

    def ip_pools
      get("/rest/ip/pool")
    end

    def dhcp_networks
      get("/rest/ip/dhcp-server/network")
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

    def bridge_interfaces
      get("/rest/interface/bridge")
    end

    # --- Write methods ---

    def create_ip_pool(name:, ranges:, comment: nil)
      data = { name: name, ranges: ranges }
      data[:comment] = comment if comment
      put("/rest/ip/pool", data)
    end

    def update_ip_pool(id, ranges:, comment: nil)
      data = { ranges: ranges }
      data[:comment] = comment if comment
      patch("/rest/ip/pool/#{id}", data)
    end

    def delete_ip_pool(id)
      delete("/rest/ip/pool/#{id}")
    end

    def add_ip_address(address:, interface:, comment: nil)
      data = { address: address, interface: interface }
      data[:comment] = comment if comment
      put("/rest/ip/address", data)
    end

    def delete_ip_address(id)
      delete("/rest/ip/address/#{id}")
    end

    def create_dhcp_network(address:, gateway:, dns_server: nil, comment: nil)
      data = { address: address, gateway: gateway }
      data[:dns_server] = dns_server if dns_server
      data[:comment] = comment if comment
      put("/rest/ip/dhcp-server/network", data)
    end

    def delete_dhcp_network(id)
      delete("/rest/ip/dhcp-server/network/#{id}")
    end

    def set_interface_disabled(name, disabled)
      patch("/rest/interface/#{name}", disabled: disabled.to_s)
    end

    private

    def request_json(request)
      request.basic_auth(@username, @password)
      response = build_http(build_uri("/")).request(request)

      case response.code.to_i
      when 200, 201, 204
        body = response.body&.strip
        body.nil? || body.empty? ? nil : JSON.parse(body)
      when 401
        raise AuthError, "Authentication failed for #{@host}"
      else
        raise Error, "HTTP #{response.code}: #{response.body.to_s.truncate(200)}"
      end
    rescue Errno::ECONNREFUSED, Errno::ETIMEDOUT, SocketError => e
      raise ConnectionError, "Cannot connect to #{@host}:#{@port} - #{e.message}"
    end

    def build_uri(path = nil)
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
