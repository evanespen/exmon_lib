defmodule ExmonLib.Extractors.Basic.RAM do
  @moduledoc """
  Extracts RAM usage statistics by reading /proc/meminfo.
  Returns a map containing total memory, available memory and usage percentage information.
  """
  
  defp parse_value(value) do
    if String.contains?(value, " ") do
      [value, unit] = String.split(value, " ")
      value = String.to_integer(value)

      if unit == "kB" do
        value * 1000
      end
    else
      try do
        String.to_integer(value)
      rescue
        _ -> value
      end
    end
  end

  @doc """
  Extracts RAM usage information by reading /proc/meminfo.

  Returns a map containing:
    * :available - Available memory in bytes
    * :total - Total system memory in bytes  
    * :percent - Memory usage percentage
  """
  def extract() do
    
    ram_stats = File.read!("/proc/meminfo")
               |> String.trim()
               |> String.split("\n")
               |> Enum.map(fn line ->

        [label | value] = String.split(line, ":")
        {label, value |> Enum.at(0) |> String.trim |> parse_value}
    end)
    |> Enum.into(%{})

    %{
      available: ram_stats["MemAvailable"],
      total: ram_stats["MemTotal"],
      percent: 100.0 * (1.0 - (ram_stats["MemAvailable"] / ram_stats["MemTotal"])) |> Float.ceil(2)
    }
  end
end