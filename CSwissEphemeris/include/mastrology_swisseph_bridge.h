#ifndef MASTROLOGY_SWISSEPH_BRIDGE_H
#define MASTROLOGY_SWISSEPH_BRIDGE_H

#ifdef __cplusplus
extern "C" {
#endif

void swe_mastrology_precess_ecl_date_to_j2000(double tjd_et, double *xdate, double *xj2000);

/* Project a J2000 *ecliptic* Cartesian vector (x, y, z) onto the solar-system
 * invariable (SSY) plane and return its raw longitude in degrees [0, 360).
 * Uses Swiss Ephemeris's exact internal constants and rotation order
 * (same as swi_trop_ra2sid_lon_sosy but starting from ecliptic J2000 and
 * without zero-point / ayan_t0 subtraction). */
double swe_mastrology_ssy_project_ecl_j2000(double x, double y, double z);

#ifdef __cplusplus
}
#endif

#endif /* MASTROLOGY_SWISSEPH_BRIDGE_H */
