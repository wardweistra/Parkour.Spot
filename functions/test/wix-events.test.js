const {
  MAX_EVENTS,
  extractWixEventsCompIdsFromHtml,
  extractWixEventsFromWarmupHtml,
  extractWixEventsInstanceFromHtml,
  fetchWixEventsCalendarEvents,
  normalizeWixEventsPageUrl,
  wixEventsPublicUrl,
  WIX_EVENTS_APP_DEFINITION_ID,
  WIX_EVENTS_DEFAULT_DETAILS_PATH,
} = require("../lib/wix-events");

/**
 * Minimal unsigned JWT with a JSON payload (signature not verified).
 * @param {Object} payload
 * @return {string}
 */
function fakeJwt(payload) {
  const header = Buffer.from(JSON.stringify({alg: "none"})).toString("base64url");
  const body = Buffer.from(JSON.stringify(payload)).toString("base64url");
  return `${header}.${body}.sig`;
}

describe("wix-events helpers", () => {
  describe("normalizeWixEventsPageUrl", () => {
    it("strips the fragment", () => {
      expect(
          normalizeWixEventsPageUrl(
              "https://www.springstofparkour.com/events#list",
          ),
      ).toBe("https://www.springstofparkour.com/events");
    });

    it("rejects BoomTech published_calendar URLs", () => {
      expect(() => normalizeWixEventsPageUrl(
          "https://example.com/api/published_calendar?instance=x",
      )).toThrow(/not a BoomTech/);
    });

    it("rejects non-http protocols", () => {
      expect(() => normalizeWixEventsPageUrl("ftp://example.com/x"))
          .toThrow(/http or https/);
    });

    it("rejects empty input", () => {
      expect(() => normalizeWixEventsPageUrl(""))
          .toThrow(/icsUrl is required/);
    });
  });

  describe("wixEventsPublicUrl", () => {
    it("returns the cleaned public page URL", () => {
      expect(
          wixEventsPublicUrl("https://www.citilimitsparkour.com/general-6#top"),
      ).toBe("https://www.citilimitsparkour.com/general-6");
    });
  });

  describe("HTML auth extraction", () => {
    const eventsInstance = fakeJwt({
      instanceId: "inst-1",
      appDefId: WIX_EVENTS_APP_DEFINITION_ID,
      metaSiteId: "meta-1",
    });
    const otherInstance = fakeJwt({
      instanceId: "inst-2",
      appDefId: "00000000-0000-0000-0000-000000000000",
    });
    const html = [
      `<html><script>`,
      `"instance":"${otherInstance}",`,
      `"instance":"${eventsInstance}",`,
      `"appsWarmupData":{"${WIX_EVENTS_APP_DEFINITION_ID}":{`,
      `"widgetcomp-mhka1h9a":{"events":{"events":[`,
      `{"id":"evt-1","title":"HAL 5 Skill Competition 2026","status":0},`,
      `{"id":"evt-2","title":"Hawaii Jam 2027","status":0}`,
      `]}}`,
      `}}`,
      `</script></html>`,
    ].join("");

    it("extracts the Events app instance JWT", () => {
      expect(extractWixEventsInstanceFromHtml(html)).toBe(eventsInstance);
    });

    it("extracts widget compIds", () => {
      expect(extractWixEventsCompIdsFromHtml(html)).toEqual([
        "comp-mhka1h9a",
      ]);
    });

    it("extracts warmup event arrays", () => {
      const events = extractWixEventsFromWarmupHtml(html);
      expect(events).toHaveLength(2);
      expect(events[0].id).toBe("evt-1");
      expect(events[1].title).toBe("Hawaii Jam 2027");
    });

    it("reads widgetTPASection events widgets", () => {
      const tpaHtml = [
        `"appsWarmupData":{"${WIX_EVENTS_APP_DEFINITION_ID}":{`,
        `"widgetTPASection_mhod7az8":{"events":{"events":[`,
        `{"id":"asn-1","title":"Sydney jam","slug":"sydney-jam","status":0}`,
        `]}}}}`,
        `"widgetTPASection_other":{"formsById":{}}`,
      ].join("");
      expect(extractWixEventsCompIdsFromHtml(tpaHtml)).toEqual([
        "comp-mhod7az8",
      ]);
      const events = extractWixEventsFromWarmupHtml(tpaHtml);
      expect(events).toHaveLength(1);
      expect(events[0].id).toBe("asn-1");
    });
  });

  describe("fetchWixEventsCalendarEvents", () => {
    const eventsInstance = fakeJwt({
      instanceId: "inst-1",
      appDefId: WIX_EVENTS_APP_DEFINITION_ID,
    });

    it("paginates the viewer API with Authorization", async () => {
      const pageHtml = [
        `"instance":"${eventsInstance}",`,
        `"widgetcomp-abc123":{"events":{"events":[]}}`,
      ].join("");
      const calls = [];
      const downloadText = async (url, options = {}) => {
        calls.push({url, headers: options.headers || {}});
        if (url.includes("/general-6")) return pageHtml;
        if (url.includes("offset=0")) {
          return JSON.stringify({
            events: [
              {id: "a", title: "A", status: 0},
              {id: "b", title: "B", status: 0},
            ],
            hasMore: true,
            total: 3,
          });
        }
        if (url.includes("offset=2")) {
          return JSON.stringify({
            events: [{id: "c", title: "C", status: 0}],
            hasMore: false,
            total: 3,
          });
        }
        throw new Error(`unexpected url ${url}`);
      };

      const result = await fetchWixEventsCalendarEvents(
          "https://www.citilimitsparkour.com/general-6#x",
          {downloadText},
      );
      expect(result.siteOrigin).toBe("https://www.citilimitsparkour.com");
      expect(result.collectionUrl)
          .toBe("https://www.citilimitsparkour.com/general-6");
      expect(result.items.map((e) => e.id)).toEqual(["a", "b", "c"]);
      expect(calls[0].url)
          .toBe("https://www.citilimitsparkour.com/general-6");
      expect(calls[1].headers.Authorization).toBe(eventsInstance);
      expect(calls[1].url).toContain("compId=comp-abc123");
      expect(calls[1].url).toContain("offset=0");
      expect(calls[2].url).toContain("offset=2");
    });

    it("calls the viewer API for widgetTPASection ids", async () => {
      const pageHtml = [
        `"instance":"${eventsInstance}",`,
        `"widgetTPASection_mhod7az8":{"events":{"events":[`,
        `{"id":"warm-1","title":"From warmup","status":0}`,
        `]}}`,
      ].join("");
      const calls = [];
      const downloadText = async (url, options = {}) => {
        calls.push({url, headers: options.headers || {}});
        if (!url.includes("/_api/")) return pageHtml;
        return JSON.stringify({
          events: [{id: "api-1", title: "From API", status: 0}],
          hasMore: false,
          total: 1,
        });
      };

      const result = await fetchWixEventsCalendarEvents(
          "https://www.parkour.asn.au/event-list",
          {downloadText},
      );
      expect(result.items.map((event) => event.id)).toEqual(["api-1"]);
      expect(calls[1].url).toContain("compId=comp-mhod7az8");
      expect(calls[1].headers.Authorization).toBe(eventsInstance);
    });

    it("falls back to widgetTPASection warmup events", async () => {
      const pageHtml = [
        `"instance":"${eventsInstance}",`,
        `"widgetTPASection_mhod7az8":{"events":{"events":[`,
        `{"id":"warm-1","slug":"sydney-jam","status":0}`,
        `]}}`,
        `<a href="https://www.parkour.asn.au/event-details/sydney-jam">`,
        `Sydney jam</a>`,
      ].join("");
      const downloadText = async (url) => {
        if (!url.includes("/_api/")) return pageHtml;
        throw new Error("Failed fetching ICS (HTTP 401)");
      };

      const result = await fetchWixEventsCalendarEvents(
          "https://www.parkour.asn.au/event-list",
          {downloadText},
      );
      expect(result.items.map((event) => event.id)).toEqual(["warm-1"]);
      expect(result.eventDetailsPath).toBe("/event-details");
    });

    it("falls back to warmup events when the viewer API fails", async () => {
      const pageHtml = [
        `"instance":"${eventsInstance}",`,
        `"widgetcomp-mhka1h9a":{"events":{"events":[`,
        `{"id":"warm-1","title":"From warmup","status":0}`,
        `]}}`,
      ].join("");
      const downloadText = async (url) => {
        if (!url.includes("/_api/")) return pageHtml;
        throw new Error("Failed fetching ICS (HTTP 401)");
      };

      const result = await fetchWixEventsCalendarEvents(
          "https://www.springstofparkour.com/events",
          {downloadText},
      );
      expect(result.items).toHaveLength(1);
      expect(result.items[0].id).toBe("warm-1");
      expect(result.eventDetailsPath).toBe(WIX_EVENTS_DEFAULT_DETAILS_PATH);
    });

    it("detects the event details path from rendered links", async () => {
      const pageHtml = [
        `"instance":"${eventsInstance}",`,
        `"widgetcomp-mhka1h9a":{"events":{"events":[`,
        `{"id":"warm-1","slug":"monthly-community-jam","status":0}`,
        `]}}`,
        `<a href="https://www.citilimitsparkour.com/classes">Classes</a>`,
        `<a data-hook="title" href="https://www.citilimitsparkour.com/`,
        `event-details-registration/monthly-community-jam">Jam</a>`,
      ].join("");
      const downloadText = async (url) => {
        if (!url.includes("/_api/")) return pageHtml;
        throw new Error("Failed fetching ICS (HTTP 401)");
      };

      const result = await fetchWixEventsCalendarEvents(
          "https://www.citilimitsparkour.com/general-6",
          {downloadText},
      );
      expect(result.eventDetailsPath).toBe("/event-details-registration");
    });

    it("throws when no events can be found", async () => {
      await expect(fetchWixEventsCalendarEvents(
          "https://example.com/events",
          {downloadText: async () => "<html>no events</html>"},
      )).rejects.toThrow(/Could not find Wix Events data/);
    });

    describe("without any events", () => {
      const page = [
        `"instance":"${eventsInstance}",`,
        `"widgetcomp-x":{"events":{"events":[]}}`,
      ].join("");
      const fetchWith = (html, api) => fetchWixEventsCalendarEvents(
          "https://example.com/events",
          {downloadText: async (url) => url.includes("/_api/") ? api() : html},
      );

      it("accepts an empty list from the viewer API", async () => {
        const result = await fetchWith(page, () => JSON.stringify({
          events: [],
          hasMore: false,
          total: 0,
        }));
        expect(result.items).toEqual([]);
        expect(result.siteOrigin).toBe("https://example.com");
      });

      it("throws when the viewer API fails", async () => {
        await expect(fetchWith(page, () => {
          throw new Error("Failed fetching ICS (HTTP 401)");
        })).rejects.toThrow(/Could not find Wix Events data/);
      });

      it("throws when the viewer API omits the event list", async () => {
        await expect(fetchWith(page, () => "{}"))
            .rejects.toThrow(/Could not find Wix Events data/);
      });

      it("throws when one of several widgets fails", async () => {
        let calls = 0;
        await expect(fetchWith(
            `${page},"widgetcomp-y":{"events":{"events":[]}}`,
            () => {
              calls += 1;
              if (calls > 1) throw new Error("Failed fetching ICS (HTTP 401)");
              return JSON.stringify({events: [], hasMore: false});
            },
        )).rejects.toThrow(/Could not find Wix Events data/);
        expect(calls).toBe(2);
      });

      it("throws when the page has no widget", async () => {
        await expect(fetchWith(`"instance":"${eventsInstance}"`, () => {
          throw new Error("should not be called");
        })).rejects.toThrow(/Could not find Wix Events data/);
      });
    });

    it("caps collected events at MAX_EVENTS", async () => {
      const pageHtml = [
        `"instance":"${eventsInstance}",`,
        `"widgetcomp-x":{"events":{"events":[]}}`,
      ].join("");
      const downloadText = async (url) => {
        if (!url.includes("/_api/")) return pageHtml;
        const parsed = new URL(url);
        const offset = Number(parsed.searchParams.get("offset") || "0");
        const events = [];
        for (let i = 0; i < 50; i++) {
          const idNum = offset + i;
          events.push({id: `e${idNum}`, title: `E${idNum}`, status: 0});
        }
        return JSON.stringify({events, hasMore: true, total: 9999});
      };
      const result = await fetchWixEventsCalendarEvents(
          "https://example.com/events",
          {downloadText},
      );
      expect(result.items.length).toBe(MAX_EVENTS);
    });
  });
});
