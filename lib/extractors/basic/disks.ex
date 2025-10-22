defmodule ExmonLib.Extractors.Basic.Disks do
  @moduledoc """
  Extracts disk I/O statistics by sampling /proc/diskstats values.
  Calculates reading and writing speeds for each disk device by comparing two samples 
  taken with 1 second interval.
  """
  
  defp stats() do
    File.stream!("/proc/diskstats")
    |> Stream.map(&String.trim/1)
    |> Stream.filter(&(&1 != ""))
    |> Enum.map(fn line ->
      parts = String.split(line)

      device_name = Enum.at(parts, 2)

      [reads_comp, reads_merg, reads_sect, reads_time, writes_comp, writes_merg, writes_sect, writes_time | _] = Enum.slice(parts, 3..-1//1) |> Enum.map(&String.to_integer/1)
      {device_name, %{
         reads_comp: reads_comp,
         reads_merg: reads_merg,
         reads_sect: reads_sect,
         reads_time: reads_time,
         writes_comp: writes_comp,
         writes_merg: writes_merg,
         writes_sect: writes_sect,
         writes_time: writes_time
      }}
    end)
    |> Enum.into(%{})
  end

  @doc """
  Extracts disk I/O statistics by comparing two samples of /proc/diskstats taken 1 second apart.

  Returns a map with disk device names as keys and nested maps containing:
    * :reading - Disk read speed in bytes per second
    * :writting - Disk write speed in bytes per second
  """
  def extract() do
    
    stats1 = stats()
    Process.sleep(1000)
    stats2 = stats()

    Map.keys(stats1) |> Enum.map(fn disk ->
            {disk, %{
              reading: (stats2[disk][:reads_sect] - stats1[disk][:reads_sect]) * 512,
              writting: (stats2[disk][:writes_sect] - stats1[disk][:writes_sect]) * 512
            }}
    end)
    |> Enum.into(%{})
  end
end