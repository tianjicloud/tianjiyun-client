/// Bound by the view layer at startup so a provider can offer the feedback
/// flow without importing the widget tree.
void Function()? subscriptionFailureFeedbackPresenter;

void presentSubscriptionFailureFeedback() =>
    subscriptionFailureFeedbackPresenter?.call();
