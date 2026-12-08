class CycleCalculator {
  
  static DateTime calculateNextPeriod(DateTime lmp, int cycleLength) {
    return lmp.add(Duration(days: cycleLength));
  }

  static int getDaysUntilNextPeriod(DateTime lmp, int cycleLength) {
    DateTime nextPeriod = calculateNextPeriod(lmp, cycleLength);
    DateTime today = DateTime.now();
    // Normalize dates to ignore time component
    DateTime todayDate = DateTime(today.year, today.month, today.day);
    DateTime nextDate = DateTime(nextPeriod.year, nextPeriod.month, nextPeriod.day);
    
    return nextDate.difference(todayDate).inDays;
  }

  static int getCurrentCycleDay(DateTime lmp) {
    DateTime today = DateTime.now();
    DateTime todayDate = DateTime(today.year, today.month, today.day);
    DateTime lmpDate = DateTime(lmp.year, lmp.month, lmp.day);
    
    // Using modulo to handle cases where user forgets to log next period 
    // and we are technically in the "next" cycle relative to the old LMP.
    // However, for correct phase tracking, we should probably just return the raw difference
    // and let the UI prompt to "Log Period" if it's past the expected date.
    // For this simple fallback logic, if days > cycleLength, we wrap around.
    
    int daysDiff = todayDate.difference(lmpDate).inDays;
    if (daysDiff < 0) return 0; // Should not happen if LMP is verified to be in past
    return daysDiff + 1; // Day 1 is the start
  }

  static String getPhase(int currentDay, int cycleLength) {
    // Estimations based on a standard 28-day model scaled to user cycle length
    
    if (currentDay <= 5) {
      return "Menstrual Phase";
    }
    
    // Ovulation is roughly 14 days before the NEXT period.
    int ovulationDay = cycleLength - 14;
    
    // Fertile window is widely considered -5 to +1 of ovulation
    if (currentDay >= ovulationDay - 5 && currentDay <= ovulationDay + 1) {
      if (currentDay == ovulationDay) {
        return "Ovulation Day";
      }
      return "Fertile Window"; // Sub-phase of Follicular/Ovulation
    }

    if (currentDay < ovulationDay) {
      return "Follicular Phase";
    } else {
      return "Luteal Phase";
    }
  }

  static String getPhaseDescription(String phase) {
    switch (phase) {
      case "Menstrual Phase":
        return "Your period has started. Focus on rest and iron-rich foods.";
      case "Follicular Phase":
        return "Energy levels are rising. Great time for creative work and exercise.";
      case "Ovulation Day":
      case "Fertile Window":
        return "Peak fertility. You may feel more social and energetic.";
      case "Luteal Phase":
        return "PMS symptoms may appear. Prioritize stress management and comfort.";
      default:
        return "Cycle tracking active.";
    }
  }
}
