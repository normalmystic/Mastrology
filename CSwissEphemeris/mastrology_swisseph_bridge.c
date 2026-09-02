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
  swi_precess(x, tjd_et, 0, J_TO_J2000);
  /* equator(J2000) -> ecliptic(J2000) */
  swi_coortrf(x, x, eps_j2000);

  xj2000[0] = x[0];
  xj2000[1] = x[1];
  xj2000[2] = x[2];
}

/*
 * Project a J2000 *ecliptic* Cartesian vector onto the solar-system invariable
 * (SSY) plane and return the raw longitude in degrees [0, 360).
 *
 * This replicates the projection half of Swiss Ephemeris's internal
 * swi_trop_ra2sid_lon_sosy() (sweph.c:3308), but:
 *  - starts from J2000 *ecliptic* coordinates (swi_trop_ra2sid_lon_sosy starts
 *    from J2000 *equatorial* and converts to ecliptic first)
 *  - does NOT subtract the zero point or ayan_t0 — the caller does that.
 *
 * Using Swiss's exact constants (SSY_PLANE_NODE_E2000, SSY_PLANE_INCL) and
 * rotation order ensures our projection matches Swiss's internal one exactly.
 */
double swe_mastrology_ssy_project_ecl_j2000(double xin0, double xin1, double xin2)
{
  double x[3];
  double plane_node = SSY_PLANE_NODE_E2000;  /* radians */
  double plane_incl = SSY_PLANE_INCL;        /* radians */

  x[0] = xin0;
  x[1] = xin1;
  x[2] = xin2;

  /* to polar coordinates */
  swi_cartpol(x, x);
  /* to solar system equator frame (subtract node) */
  x[0] -= plane_node;
  swi_polcart(x, x);
  /* tilt onto the invariable plane */
  swi_coortrf(x, x, plane_incl);
  /* back to polar — x[0] is longitude relative to the plane node */
  swi_cartpol(x, x);

  /* absolute SSY plane longitude in degrees */
  return swe_degnorm(x[0] * RADTODEG + SSY_PLANE_NODE_E2000 * RADTODEG);
}
