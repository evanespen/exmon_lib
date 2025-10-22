defmodule ExmonLib.Extractors.Basic.Uptime do
  @moduledoc """
  Extracts system uptime information by executing the 'uptime' command.
  Calculates the system boot time and duration since system start.
  """
  
  @doc """
  Extracts system uptime information by running the 'uptime' command.

  Returns a map containing:
    * :up_for - Number of seconds the system has been running
    * :up_since - Unix timestamp when the system was booted
  """
  def extract() do
     {boot_time, _} = System.cmd("uptime", ["-s"])
     boot_time_seconds = boot_time |> String.trim |> NaiveDateTime.from_iso8601!() |> DateTime.from_naive!("Etc/UTC") |> DateTime.to_unix

     hour_difference = :calendar.time_difference(:calendar.universal_time, :calendar.local_time)
                |> Tuple.to_list
                |> Enum.at(1)
                |> Tuple.to_list
                |> Enum.at(0)

     boot_time_utc_seconds = boot_time_seconds + hour_difference * 3600

     current_time_utc_seconds = DateTime.utc_now() |> DateTime.to_unix()

     %{
       up_for: current_time_utc_seconds - boot_time_utc_seconds,
       up_since: boot_time_utc_seconds
     }
  end
end