#property strict
#property service
#include "R_binding.mqh"
#define R_TAG            "AR03RefPartStopV2|"
#define R_MAX_PROBES     12
#define R_CADENCE_MS     100
#define R_HARD_STOP_MS   220
#define R_SPLIT_PROBE    2
#define R_SPLIT_DELAY_MS 400
#include "AR03RefKernelV2.mqh"
