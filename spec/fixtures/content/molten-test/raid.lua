-- Golden-file fixture: covers every schema feature and markup token. Changing it means `make golden`.
return {
  id = "molten-test",
  name = "Molten Test",
  order = 2,
  wings = {
    { name = "First wing", bosses = { "flame-lord" } },
    { name = "Second wing", bosses = { "tank-only" } },
  },
}
