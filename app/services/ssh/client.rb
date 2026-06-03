require "net/ssh"

module Ssh
  class Error < StandardError; end
  class ConnectionError < Error; end

  class Client
    def initialize(host:, username:, password: nil, port: 22, timeout: 10)
      @host = host
      @username = username
      @password = password
      @port = port
      @timeout = timeout
      @os = nil
    end

    # Execute a command and return stdout
    def exec(command)
      stdout = ""
      stderr = ""

      Net::SSH.start(@host, @username, password: @password, port: @port, timeout: @timeout,
                     non_interactive: true, verify_host_key: :never) do |ssh|
        ssh.exec!(command) do |_channel, _stream, data|
          stdout << data if data
        end
      end

      stdout.strip
    rescue Net::SSH::AuthenticationFailed => e
      raise Error, "Authentication failed for #{@host}: #{e.message}"
    rescue Net::SSH::ConnectionTimeout, Errno::ECONNREFUSED, Errno::ETIMEDOUT => e
      raise ConnectionError, "Cannot connect to #{@host}: #{e.message}"
    end

    # Autodetect OS
    def detect_os
      @os ||= begin
        uname = exec("uname -s 2>/dev/null") rescue ""
        case uname
        when /Linux/i   then :linux
        when /FreeBSD/i then :freebsd
        else :unknown
        end
      end
    end

    # --- System info ---

    def system_info
      case detect_os
      when :linux
        linux_system_info
      when :freebsd
        freebsd_system_info
      else
        generic_system_info
      end
    end

    def identity
      exec("hostname") rescue @host
    end

    def interfaces
      case detect_os
      when :linux
        parse_linux_interfaces
      when :freebsd
        parse_freebsd_interfaces
      else
        []
      end
    end

    def ip_addresses
      case detect_os
      when :linux
        parse_linux_ip_addresses
      when :freebsd
        exec("ifconfig | grep 'inet '") rescue ""
      else
        ""
      end
    end

    def routes
      case detect_os
      when :linux
        exec("ip route show 2>/dev/null || route -n")
      when :freebsd
        exec("netstat -rn | head -30")
      else
        ""
      end
    end

    def firewall_rules
      case detect_os
      when :linux
        exec("iptables -L -n 2>/dev/null || nft list ruleset 2>/dev/null") rescue ""
      when :freebsd
        exec("pfctl -s rules 2>/dev/null") rescue ""
      else
        ""
      end
    end

    def wireguard_interfaces
      exec("wg show interfaces 2>/dev/null") rescue ""
    end

    def wireguard_peers
      exec("wg show 2>/dev/null") rescue ""
    end

    private

    def linux_system_info
      {
        "board-name" => exec("cat /sys/class/dmi/id/product_name 2>/dev/null")&.strip || "Linux",
        "cpu" => exec("grep 'model name' /proc/cpuinfo 2>/dev/null | head -1 | cut -d: -f2")&.strip || "Unknown",
        "cpu-count" => exec("nproc 2>/dev/null")&.strip || "1",
        "total-memory" => exec("grep MemTotal /proc/meminfo 2>/dev/null | awk '{print $2*1024}'")&.strip || "0",
        "free-memory" => exec("grep MemAvailable /proc/meminfo 2>/dev/null | awk '{print $2*1024}'")&.strip || "0",
        "version" => exec("uname -r")&.strip || "Unknown",
        "uptime" => exec("uptime -p 2>/dev/null")&.strip || exec("uptime")&.strip || "Unknown",
        "platform" => "Linux",
        "architecture-name" => exec("uname -m")&.strip || "Unknown"
      }
    end

    def freebsd_system_info
      {
        "board-name" => exec("sysctl -n hw.model 2>/dev/null")&.strip || "FreeBSD",
        "cpu" => exec("sysctl -n hw.model 2>/dev/null")&.strip || "Unknown",
        "cpu-count" => exec("sysctl -n hw.ncpu 2>/dev/null")&.strip || "1",
        "total-memory" => (exec("sysctl -n hw.physmem 2>/dev/null")&.strip || "0"),
        "free-memory" => "0",
        "version" => exec("uname -r")&.strip || "Unknown",
        "uptime" => exec("uptime")&.strip || "Unknown",
        "platform" => "FreeBSD",
        "architecture-name" => exec("uname -m")&.strip || "Unknown"
      }
    end

    def generic_system_info
      {
        "board-name" => "Unknown",
        "version" => exec("uname -r")&.strip || "Unknown",
        "platform" => "Unknown"
      }
    end

    def parse_linux_interfaces
      output = exec("ip -j link show 2>/dev/null")
      return parse_json_interfaces(output) if output&.start_with?("[")

      # Fallback: parse `ip link show`
      lines = exec("ip link show 2>/dev/null")&.split("\n") || []
      lines.each_slice(2).map do |header, _|
        next unless header
        if header =~ /^\d+:\s+(\S+):/
          name = $1
          up = header.include?("<UP")
          {
            "name" => name,
            "type" => "ethernet",
            "running" => up.to_s,
            "disabled" => (!up).to_s,
            "mac_address" => ""
          }
        end
      end.compact
    end

    def parse_freebsd_interfaces
      lines = exec("ifconfig -l 2>/dev/null")&.split || []
      lines.map do |name|
        {
          "name" => name,
          "type" => "ethernet",
          "running" => "true",
          "disabled" => "false",
          "mac_address" => ""
        }
      end
    end

    def parse_linux_ip_addresses
      exec("ip -4 addr show 2>/dev/null | grep inet") rescue ""
    end

    def parse_json_interfaces(json_str)
      return [] unless json_str&.start_with?("[")
      data = JSON.parse(json_str)
      data.map do |iface|
        {
          "name" => iface["ifname"],
          "type" => iface["link_type"] || "ethernet",
          "running" => (iface["flags"] || []).include?("UP") ? "true" : "false",
          "disabled" => "false",
          "mac_address" => iface["address"] || ""
        }
      end
    rescue
      []
    end
  end
end
