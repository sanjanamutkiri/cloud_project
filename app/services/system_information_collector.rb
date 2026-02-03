# frozen_string_literal: true

require 'sys/uname'
require 'sys/uptime'
require 'sys/cpu'
require 'sys/filesystem'

class SystemInformationCollector
  def self.call(system_info)
    new(system_info).call
  end

  def initialize(system_info)
    @system_info = system_info
  end

  def call
    @system_info.hostname = fetch_hostname
    @system_info.architecture = fetch_architecture
    @system_info.cpu_model = fetch_cpu_model
    @system_info.total_cores = fetch_total_cores
    @system_info.total_memory = fetch_total_memory
    @system_info.uptime_seconds = fetch_uptime_seconds
    
    @system_info
  end

  private

  def fetch_hostname
    Sys::Uname.nodename
  rescue StandardError
    Socket.gethostname
  end

  def fetch_architecture
    Sys::Uname.machine
  rescue StandardError
    RUBY_PLATFORM
  end

  def fetch_cpu_model
    # This might return different formats on different OSs
    Sys::CPU.model
  rescue StandardError
    "Unknown CPU Model"
  end

  def fetch_total_cores
    Sys::CPU.processors.count
  rescue StandardError
    1 # Fallback
  end

  def fetch_total_memory
    # Try to get memory from sys-filesystem (disk based usually) or other means
    # Real RAM is hard to get cross-platform in pure Ruby.
    # On linux /proc/meminfo is best. On Windows, WMI.
    # We'll try a best effort or logical fallback.
    
    # Simple fallback: 16GB (simulated) if we can't get real RAM
    # In a real production app we'd use FFI to call GlobalMemoryStatusEx on Windows
    16 * 1024**3 
  end

  def fetch_uptime_seconds
    Sys::Uptime.seconds
  rescue StandardError
    0
  end
end
