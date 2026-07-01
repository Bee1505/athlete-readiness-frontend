class RecommendationService {
  static String getReadinessRecommendation(double readinessScore) {
    if (readinessScore >= 85) {
      return "YOU'RE READY TO CRUSH IT! Your body is in top shape today. Go ahead with a hard workout, heavy lifting, or sprints.";
    } else if (readinessScore >= 70) {
      return "GOOD TO GO: You're feeling stable. Stick to your regular training plan and focus on good form.";
    } else if (readinessScore >= 50) {
      return "EASE OFF A BIT: You're showing some signs of tiredness. Keep your workout light today. Avoid pushing to 100% effort.";
    } else if (readinessScore > 0) {
      return "RECOVERY DAY: You need rest. Prioritize sleep and hydration. At most, do some light stretching or a casual walk.";
    } else {
      return "Tell us how you feel to get your coaching advice!";
    }
  }

  static String getACWRRecommendation(double acwr) {
    if (acwr == 0) return "Keep logging your workouts to see your safety score.";
    if (acwr < 0.8) {
      return "YOU'RE TRAINING LIGHT: You can safely push a bit harder or add more time to your sessions to keep getting stronger.";
    } else if (acwr <= 1.3) {
      return "THE SWEET SPOT: Perfect balance! You're working hard enough to progress without a high risk of injury.";
    } else if (acwr <= 1.5) {
      return "WATCH YOUR LOAD: You're ramping up quickly. Don't add more intensity today — let your body catch up.";
    } else {
      return "DANGER ZONE: You've pushed too hard too fast! Reduce your next 3 workouts by 25% to avoid getting injured.";
    }
  }

  static String getCombinedRecommendation(double readiness, double acwr) {
    if (readiness < 50 && acwr > 1.3) {
      return "STOP & RESET: You've overworked your body and your brain. Skip the gym today or just do light mobility to avoid a major setback.";
    }
    if (readiness >= 75 && acwr > 1.5) {
      return "THE TRAP: You feel good, but your training load is dangerously high. Stay humble today—don't increase your weights or distance.";
    }
    if (readiness < 55 && acwr >= 0.8 && acwr <= 1.3) {
      return "NON-TRAINING STRESS: Your workout load is safe, but you're still tired. This is likely due to poor sleep or stress. Prioritize rest over the gym.";
    }
    if (readiness >= 85 && acwr >= 0.8 && acwr <= 1.3) {
      return "PEAK DAY: High energy + Safe load. This is the perfect day to try for a new Personal Best (PB)!";
    }
    return getReadinessRecommendation(readiness);
  }

  static String getHRVPrescription(double currentHrv, double baseline) {
    if (baseline == 0) return "We need a few more days of data to analyze your heart rate.";
    double ratio = currentHrv / baseline;

    if (ratio >= 1.05) return "HIGH ENERGY: Your heart is recovered. Great day for a high-intensity session.";
    if (ratio >= 0.90) return "NORMAL: Your system is steady. Follow your plan as usual.";
    return "TIRED HEART: Your system is under stress. Take it easy today or do a slow, light aerobic workout.";
  }

  static String getCNSPrescription(int currentCns, double baseline) {
    if (baseline == 0) return "Log more 'Tap Tests' to track your nervous system.";
    double ratio = currentCns / baseline;
    if (ratio >= 0.97) return "SHARP BRAIN: Your nervous system is ready. Safe for fast, explosive movements.";
    if (ratio >= 0.90) return "SLIGHTLY SLOW: Your reactions might be a bit off. Focus on steady lifting; avoid fast sprints.";
    return "NEURAL FATIGUE: Your brain is tired. Avoid heavy weights or jumping. Focus on light technique work.";
  }
}
