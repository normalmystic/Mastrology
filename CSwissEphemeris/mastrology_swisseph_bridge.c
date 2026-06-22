#include "include/swephexp.h"
#include "include/mastrology_swisseph_bridge.h"
#include "sweph/src/sweph.h"
#include "sweph/src/swephlib.h"

/*
 * Project-local bridge for one Swiss Ephemeris internal operation that is not
 * part of the public API: precessing an ecliptic-of-date vector back into the
 * J2000 ecliptic frame. Keeping this in C lets Swiss Ephemeris choose its own
 * precession/obliquity model instead of duplicating those coefficients in Swift.
 */
void swe_mastrology_precess_ecl_date_to_j2000(double tjd_et, double *xdate, double *xj2000)
{
  double x[3];
  double eps_date = swi_epsiln(tjd_et, 0);
  double eps_j2000 = swi_epsiln(J2000, 0);

  x[0] = xdate[0];
  x[1] = xdate[1];
  x[2] = xdate[2];

  /* ecliptic(date) -> equator(date) */
  swi_coortrf(x, x, -eps_date);
  /* equator(date) -> equator(J2000) */
  swi_precess(x, tjd_et, 0, 1);
  /* equator(J2000) -> ecliptic(J2000) */
  swi_coortrf(x, x, eps_j2000);

  xj2000[0] = x[0];
  xj2000[1] = x[1];
  xj2000[2] = x[2];
}
