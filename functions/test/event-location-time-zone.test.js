const {
  EVENT_TIME_ZONE_SOURCE_LOCATION,
  resolveTimedEventTimeZonesFromLocation,
} = require("../lib/event-location-time-zone");
const {
  EVENT_TIME_ZONE_SOURCE_FEED,
  EVENT_TIME_ZONE_SOURCE_SOURCE_DEFAULT,
} = require("../lib/event-sync");

const timed = (overrides = {}) => ({
  externalEventKey: "k1",
  title: "Jam",
  isDateOnly: false,
  address: "Parkourpark West, Amsterdam",
  ...overrides,
});

describe("resolveTimedEventTimeZonesFromLocation", () => {
  it("looks up the zone from the geocoded address", async () => {
    const event = timed();
    const geocodeAddress = jest.fn(async () => ({
      latitude: 52.37,
      longitude: 4.9,
    }));
    const lookupTimeZone = jest.fn(async () => "Europe/Amsterdam");

    const stats = await resolveTimedEventTimeZonesFromLocation([event], {
      geocodeAddress,
      lookupTimeZone,
      sourceDefaultTimeZone: "Europe/Berlin",
    });

    expect(event.timeZone).toBe("Europe/Amsterdam");
    expect(event.timeZoneSource).toBe(EVENT_TIME_ZONE_SOURCE_LOCATION);
    expect(geocodeAddress).toHaveBeenCalledWith("Parkourpark West, Amsterdam");
    expect(lookupTimeZone).toHaveBeenCalledWith(52.37, 4.9);
    expect(stats.fromLocation).toBe(1);
  });

  it("prefers the event's own coordinates over geocoding", async () => {
    const event = timed({latitude: -23.55, longitude: -46.63});
    const geocodeAddress = jest.fn();
    const lookupTimeZone = jest.fn(async () => "America/Sao_Paulo");

    await resolveTimedEventTimeZonesFromLocation([event], {
      geocodeAddress,
      lookupTimeZone,
      sourceDefaultTimeZone: "Europe/Prague",
    });

    expect(geocodeAddress).not.toHaveBeenCalled();
    expect(event.timeZone).toBe("America/Sao_Paulo");
  });

  it("uses stored coordinates while the address is unchanged", async () => {
    const event = timed();
    const existing = {address: event.address, latitude: 53.2, longitude: 6.56};
    const geocodeAddress = jest.fn();
    const lookupTimeZone = jest.fn(async () => "Europe/Amsterdam");

    await resolveTimedEventTimeZonesFromLocation([event], {
      getExistingData: () => existing,
      geocodeAddress,
      lookupTimeZone,
    });

    expect(geocodeAddress).not.toHaveBeenCalled();
    expect(lookupTimeZone).toHaveBeenCalledWith(53.2, 6.56);
  });

  it("geocodes again when the address changed", async () => {
    const event = timed({address: "Groningen"});
    const existing = {address: "Utrecht", latitude: 52.09, longitude: 5.12};
    const geocodeAddress = jest.fn(async () => ({
      latitude: 53.2,
      longitude: 6.56,
    }));
    const lookupTimeZone = jest.fn(async () => "Europe/Amsterdam");

    await resolveTimedEventTimeZonesFromLocation([event], {
      getExistingData: () => existing,
      geocodeAddress,
      lookupTimeZone,
    });

    expect(geocodeAddress).toHaveBeenCalledWith("Groningen");
    expect(lookupTimeZone).toHaveBeenCalledWith(53.2, 6.56);
  });

  it("reuses a zone an earlier sync looked up for the same address",
      async () => {
        const event = timed();
        const existing = {
          address: event.address,
          latitude: 52.37,
          longitude: 4.9,
          timeZone: "Europe/Amsterdam",
          timeZoneSource: EVENT_TIME_ZONE_SOURCE_LOCATION,
        };
        const lookupTimeZone = jest.fn();

        const stats = await resolveTimedEventTimeZonesFromLocation([event], {
          getExistingData: () => existing,
          lookupTimeZone,
        });

        expect(lookupTimeZone).not.toHaveBeenCalled();
        expect(event.timeZone).toBe("Europe/Amsterdam");
        expect(event.timeZoneSource).toBe(EVENT_TIME_ZONE_SOURCE_LOCATION);
        expect(stats.reused).toBe(1);
      });

  it("looks up each place once per run", async () => {
    const events = [
      timed({externalEventKey: "a", latitude: 52.37, longitude: 4.9}),
      timed({externalEventKey: "b", latitude: 52.37, longitude: 4.9}),
    ];
    const lookupTimeZone = jest.fn(async () => "Europe/Amsterdam");

    await resolveTimedEventTimeZonesFromLocation(events, {lookupTimeZone});

    expect(lookupTimeZone).toHaveBeenCalledTimes(1);
    expect(events.map((e) => e.timeZone)).toEqual([
      "Europe/Amsterdam",
      "Europe/Amsterdam",
    ]);
  });

  it("falls back to the source default without a location", async () => {
    const event = timed({address: undefined});
    const lookupTimeZone = jest.fn();

    const stats = await resolveTimedEventTimeZonesFromLocation([event], {
      lookupTimeZone,
      sourceDefaultTimeZone: "Europe/Amsterdam",
    });

    expect(lookupTimeZone).not.toHaveBeenCalled();
    expect(event.timeZone).toBe("Europe/Amsterdam");
    expect(event.timeZoneSource).toBe(EVENT_TIME_ZONE_SOURCE_SOURCE_DEFAULT);
    expect(stats.fromSourceDefault).toBe(1);
  });

  it("falls back to the source default when the lookup fails", async () => {
    const event = timed({latitude: 52.37, longitude: 4.9});
    const warn = jest.fn();

    await resolveTimedEventTimeZonesFromLocation([event], {
      lookupTimeZone: async () => {
        throw new Error("quota");
      },
      sourceDefaultTimeZone: "Europe/Amsterdam",
      warn,
    });

    expect(event.timeZone).toBe("Europe/Amsterdam");
    expect(event.timeZoneSource).toBe(EVENT_TIME_ZONE_SOURCE_SOURCE_DEFAULT);
    expect(warn).toHaveBeenCalledWith(
        "locationTimeZone.lookupFailed",
        expect.objectContaining({error: "quota"}),
    );
  });

  it("leaves the event without a zone when nothing resolves", async () => {
    const event = timed({address: undefined});

    const stats = await resolveTimedEventTimeZonesFromLocation([event], {
      lookupTimeZone: jest.fn(),
    });

    expect(event.timeZone).toBeUndefined();
    expect(event.timeZoneSource).toBeUndefined();
    expect(stats.unresolved).toBe(1);
  });

  it("keeps zones the feed provided and skips all-day events", async () => {
    const fromFeed = timed({
      timeZone: "Europe/Berlin",
      timeZoneSource: EVENT_TIME_ZONE_SOURCE_FEED,
      latitude: 52.37,
      longitude: 4.9,
    });
    const allDay = timed({isDateOnly: true, latitude: 52.37, longitude: 4.9});
    const lookupTimeZone = jest.fn(async () => "Europe/Amsterdam");

    await resolveTimedEventTimeZonesFromLocation([fromFeed, allDay], {
      lookupTimeZone,
      sourceDefaultTimeZone: "Europe/Amsterdam",
    });

    expect(lookupTimeZone).not.toHaveBeenCalled();
    expect(fromFeed.timeZone).toBe("Europe/Berlin");
    expect(fromFeed.timeZoneSource).toBe(EVENT_TIME_ZONE_SOURCE_FEED);
    expect(allDay.timeZone).toBeUndefined();
  });
});
