import {SITE_NAME} from "./brand";
import {countryInPhrase, upcomingEventsPhrase} from "./citation";
import type {AboutStats, EventSummary} from "./types";

/** Heading copy for /events (code "") or /events/{cc}. */
export type EventsHeaderCopy = {
  /** "" for all countries, else a lowercase ISO country code. */
  code: string;
  /** Page title and h1: "Events" or "Events in Canada". */
  title: string;
  /** Meta description; also opens the lede when the selection has events. */
  description: string;
  /** No upcoming events for this selection. */
  empty: boolean;
  /** "Canada", "the Netherlands"; empty for all countries. */
  inPhrase: string;
};

function capitalize(text: string): string {
  return `${text.charAt(0).toUpperCase()}${text.slice(1)}`;
}

export function eventsHeaderCopy(
  events: EventSummary[],
  stats: AboutStats,
  countryCode = "",
): EventsHeaderCopy {
  const code = countryCode.trim().toLowerCase();
  if (!code) {
    const phrase = upcomingEventsPhrase({
      ...stats,
      upcomingEventCount: stats.upcomingEventCount ?? events.length,
    });
    return {
      code,
      title: "Events",
      description: phrase
        ? `${capitalize(phrase)} on ${SITE_NAME}: jams, workshops, and gatherings from the parkour community.`
        : `Upcoming public parkour events from the ${SITE_NAME} community.`,
      empty: events.length === 0,
      inPhrase: "",
    };
  }

  const count = events.filter(
    (event) => event.countryCode?.trim().toLowerCase() === code,
  ).length;
  const inPhrase = countryInPhrase(code);
  const phrase = upcomingEventsPhrase({
    ...stats,
    upcomingEventCount: count,
    eventCountryCount: undefined,
  });
  return {
    code,
    title: `Events in ${inPhrase}`,
    description:
      count === 0
        ? `No upcoming parkour events in ${inPhrase} on ${SITE_NAME} right now.`
        : phrase
          ? `${capitalize(phrase)} in ${inPhrase} on ${SITE_NAME}: jams, workshops, and gatherings from the parkour community.`
          : `Upcoming public parkour events in ${inPhrase} from the ${SITE_NAME} community.`,
    empty: count === 0,
    inPhrase,
  };
}
