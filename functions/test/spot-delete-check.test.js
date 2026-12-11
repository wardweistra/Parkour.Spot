const {countSpotDeleteBlockers} = require("../lib/spot-delete-check");

/**
 * Fake Firestore supporting where(==, array-contains).count().get().
 * @param {Object<string, Array<Object>>} collections
 * @return {Object}
 */
function fakeDb(collections) {
  return {
    collection(name) {
      return {
        where(field, op, value) {
          const docs = (collections[name] || []).filter((d) => (
            op === "array-contains" ?
              Array.isArray(d[field]) && d[field].includes(value) :
              d[field] === value
          ));
          return {count: () => ({get: async () => ({data: () => ({count: docs.length})})})};
        },
      };
    },
  };
}

describe("countSpotDeleteBlockers", () => {
  it("counts everything linked to the spot, private or not", async () => {
    const db = fakeDb({
      ratings: [{spotId: "s1"}, {spotId: "s2"}],
      spots: [{duplicateOf: "s1"}, {duplicateOf: null}],
      spotCheckIns: [{spotId: "s1", isPrivate: true}, {spotId: "s1"}],
      spotTrainingPlans: [{spotId: "s1", isPrivate: true}],
      spotLists: [
        {spotIds: ["s1", "s9"], visibility: "private"},
        {spotIds: ["s9"]},
        {spotIds: ["s1"]},
      ],
      events: [
        {spotIds: ["s1", "s2"], hidden: true},
        {spotIds: ["s2"]},
        {spotIds: []},
      ],
      users: [
        {visited: ["s1"], wantToVisit: ["s2"]},
        {visited: ["s1", "s2"]},
        {wantToVisit: ["s1"]},
      ],
    });
    await expect(countSpotDeleteBlockers(db, " s1 ")).resolves.toEqual({
      ratings: 1,
      duplicateSpots: 1,
      checkIns: 2,
      trainingPlans: 1,
      spotLists: 2,
      events: 1,
      visited: 2,
      wantToVisit: 1,
    });
  });

  it("is all zero for an unused spot", async () => {
    await expect(countSpotDeleteBlockers(fakeDb({}), "s1")).resolves.toEqual({
      ratings: 0, duplicateSpots: 0, checkIns: 0, trainingPlans: 0, spotLists: 0,
      events: 0, visited: 0, wantToVisit: 0,
    });
  });

  it("needs a spot id", async () => {
    await expect(countSpotDeleteBlockers(fakeDb({}), "")).rejects.toThrow("spotId");
  });

  it("fails rather than report zero when a count is missing", async () => {
    const db = {
      collection: () => ({where: () => ({count: () => ({get: async () => ({data: () => ({})})})})}),
    };
    await expect(countSpotDeleteBlockers(db, "s1")).rejects.toThrow("No count");
  });
});
