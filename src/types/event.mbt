///|
/// Mass larval release event configuration
pub struct ReleaseEvent {
  event_id : Int
  source_reef_id : Int
  start_time_hours : Double
  particle_count : Int
  larval_traits : LarvalTraits
} derive(Debug, Eq)

///|
/// Creates a new release event
pub fn ReleaseEvent::new(
  event_id~ : Int,
  source_reef_id~ : Int,
  start_time_hours? : Double = 0.0,
  particle_count? : Int = 1000,
  larval_traits? : LarvalTraits = LarvalTraits::acropora_default(),
) -> ReleaseEvent {
  { event_id, source_reef_id, start_time_hours, particle_count, larval_traits }
}

///|
/// Seasonal mass spawning calendar manager
pub struct SpawningCalendar {
  lunar_day_peak : Int
  water_temp_threshold : Double
  events : Array[ReleaseEvent]
} derive(Debug, Eq)

///|
/// Creates spawning calendar
pub fn SpawningCalendar::new(
  lunar_day_peak? : Int = 5,
  water_temp_threshold? : Double = 27.5,
) -> SpawningCalendar {
  { lunar_day_peak, water_temp_threshold, events: [] }
}

///|
/// Adds release event to calendar
pub fn SpawningCalendar::add_event(
  self : SpawningCalendar,
  event : ReleaseEvent,
) -> Unit {
  self.events.push(event)
}

///|
/// Gets all release events scheduled for a specific time window [start_h, end_h]
pub fn SpawningCalendar::get_events_in_window(
  self : SpawningCalendar,
  start_hours : Double,
  end_hours : Double,
) -> Array[ReleaseEvent] {
  let matched = []
  for e in self.events {
    if e.start_time_hours >= start_hours && e.start_time_hours <= end_hours {
      matched.push(e)
    }
  }
  matched
}
