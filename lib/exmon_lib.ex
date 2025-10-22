defmodule ExmonLib do
  @moduledoc """
  ExmonLib provides functionality to extract system metrics and monitoring data.
  It collects information about CPU, RAM, disks, filesystem, and uptime from the host system.
  """
  
  @doc """
  Extracts system metrics from the current host.

  Returns a map with the hostname as key and a nested map containing:
    * :cpu - CPU usage statistics
    * :ram - Memory usage information
    * :disks - Physical disk statistics
    * :fs - Filesystem usage data
    * :uptime - System uptime information
  """
  def extract do
    {:ok, hostname} = :inet.gethostname
    hostname = to_string(hostname)

    # TODO: Implement network stats

    Map.put(%{}, hostname, %{
      cpu: ExmonLib.Extractors.Basic.CPU.extract,
      ram: ExmonLib.Extractors.Basic.RAM.extract,
      disks: ExmonLib.Extractors.Basic.Disks.extract,
      fs: ExmonLib.Extractors.Basic.FS.extract,
      uptime: ExmonLib.Extractors.Basic.Uptime.extract
    })
  end
end
