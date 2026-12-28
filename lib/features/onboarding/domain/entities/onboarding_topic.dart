/// The onboarding topics shown one per screen, in this exact order
/// (data-model.md: `OnboardingTopic.values` **is** the sequence and step
/// count driving the progress indicator — FR-002). Cut from five to three
/// by 024: what the app is for, its second half, and where the data lives.
enum OnboardingTopic { moneyBetweenPeople, incomeExpense, privateByDefault }
