///|
/// Larval Release Event at a specific source reef patch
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
