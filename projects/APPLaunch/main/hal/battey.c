#include <string.h>
#include "battery.h"
#include "thpool.h"

extern threadpool g_launch_thread_pool;

void get_power_info(void);

static void _battery_timer_cb(void *arg)
{
    int *workingp = (int *)arg;
    /* get_power_info(); disabled for ZeroCalc test build */
    *workingp = 0;
}


void battery_timer_cb(lv_timer_t *timer)
{
    static int working = 0;
    if(working)
        return;
    working = 1;
    thpool_add_work(g_launch_thread_pool, _battery_timer_cb, &working);
}