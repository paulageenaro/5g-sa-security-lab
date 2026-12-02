// Provisions lab subscribers in the Open5GS UDR (MongoDB).
// Document layout copied from upstream misc/db/open5gs-dbctl ("add").
// Idempotent: re-running replaces the subscribers instead of duplicating them.
const OPC = "E8ED289DEBA952E4283B54E88E6183CA";
const K   = "465B5CE8B199B49FAA5F0A2EE238A6BC";

// imsi-001010000000099 (ue-rogue) is deliberately NOT provisioned.
const subscribers = [
  "001010000000001", // ue          (baseline)
  "001010000000002", // ue-suci     (Scenario 03)
  "001010000000003", // ue-ntn      (Scenario 06)
];

const gbps = { value: NumberInt(1000000000), unit: NumberInt(0) };

for (const imsi of subscribers) {
  const doc = {
    schema_version: NumberInt(1),
    imsi: imsi,
    msisdn: [], imeisv: [], mme_host: [], mm_realm: [], purge_flag: [],
    slice: [{
      sst: NumberInt(1),
      default_indicator: true,
      session: [{
        name: "internet",
        type: NumberInt(3),
        qos: {
          index: NumberInt(9),
          arp: {
            priority_level: NumberInt(8),
            pre_emption_capability: NumberInt(1),
            pre_emption_vulnerability: NumberInt(2),
          },
        },
        ambr: { downlink: gbps, uplink: gbps },
        pcc_rule: [],
        _id: new ObjectId(),
      }],
      _id: new ObjectId(),
    }],
    security: { k: K, op: null, opc: OPC, amf: "8000" },
    ambr: { downlink: gbps, uplink: gbps },
    access_restriction_data: 32,
    network_access_mode: 0,
    subscriber_status: 0,
    operator_determined_barring: 0,
    subscribed_rau_tau_timer: 12,
    __v: 0,
  };
  db.subscribers.replaceOne({ imsi: imsi }, doc, { upsert: true });
  print("[+] provisioned imsi-" + imsi);
}
print("[i] total subscribers: " + db.subscribers.countDocuments());
