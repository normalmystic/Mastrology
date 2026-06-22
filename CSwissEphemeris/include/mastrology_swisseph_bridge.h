#ifndef MASTROLOGY_SWISSEPH_BRIDGE_H
#define MASTROLOGY_SWISSEPH_BRIDGE_H

#ifdef __cplusplus
extern "C" {
#endif

void swe_mastrology_precess_ecl_date_to_j2000(double tjd_et, double *xdate, double *xj2000);

#ifdef __cplusplus
}
#endif

#endif /* MASTROLOGY_SWISSEPH_BRIDGE_H */
