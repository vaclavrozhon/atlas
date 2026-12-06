"""Least-squares logistic projection of the daily cumulative share of public solutions."""

from datetime import date
from math import log, tanh


def raw_logistic_fit(points, total, reviewed_on):
    """Return the daily rate and midpoint in days from the first timeline point."""
    start = date.fromisoformat(points[0][0])
    span = (date.fromisoformat(reviewed_on) - start).days
    if not total or span < 1:
        return None
    changes = {(date.fromisoformat(day) - start).days: count for day, count in points}
    count = 0
    samples = []
    for day in range(span + 1):
        count = changes.get(day, count)
        samples.append((day / span, count / total))

    first, last = samples[0][1], samples[-1][1]
    if first == last or sum(0 < share < 1 for _, share in samples) < 2:
        return None  # Constant shares and a single transition day do not identify a curve.

    def seed_logit(share):
        # This continuity correction is only for the starting guess at 0 or 1.
        return log((share * total + 0.5) / ((1 - share) * total + 0.5))

    # Fit sigmoid(slope * t + intercept) with equally weighted calendar days.
    # Scaling t to [0, 1] keeps the two Gauss–Newton directions comparable.
    intercept = seed_logit(first)
    slope = seed_logit(last) - intercept

    def value(t, slope, intercept):
        return (1 + tanh((slope * t + intercept) / 2)) / 2

    for _ in range(100):
        slope_norm = offset_norm = cross = 0.0
        slope_rhs = offset_rhs = loss = 0.0
        for t, share in samples:
            prediction = value(t, slope, intercept)
            residual = share - prediction
            offset_deriv = prediction * (1 - prediction)
            slope_deriv = t * offset_deriv
            slope_norm += slope_deriv ** 2
            offset_norm += offset_deriv ** 2
            cross += slope_deriv * offset_deriv
            slope_rhs += slope_deriv * residual
            offset_rhs += offset_deriv * residual
            loss += residual * residual

        determinant = slope_norm * offset_norm - cross ** 2
        if determinant <= 1e-14 * slope_norm * offset_norm:
            return None
        slope_step = (offset_norm * slope_rhs - cross * offset_rhs) / determinant
        intercept_step = (slope_norm * offset_rhs - cross * slope_rhs) / determinant
        if max(abs(slope_step), abs(intercept_step)) < 1e-8:
            break
        # Shorten the step if linearizing the curve overestimated the improvement.
        step = 1.0
        while step >= 2 ** -24:
            next_slope = slope + step * slope_step
            next_intercept = intercept + step * intercept_step
            if next_slope > 0 and sum((value(t, next_slope, next_intercept) - y) ** 2
                                      for t, y in samples) < loss:
                break
            step /= 2
        else:
            break  # No further decrease at floating-point precision.
        slope, intercept = next_slope, next_intercept
    else:
        return None

    rate = slope / span
    return {'rate': rate, 'midpoint': -intercept / rate}
