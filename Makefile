# Convenience wrapper -- every target is a plain docker compose / script call.
CORE = mongo nrf scp ausf udm udr pcf nssf bsf smf upf amf gnb
NAME ?= capture

.PHONY: setup build up provision ue status test capture logs attacks suci ntn down clean

setup:      ## load SCTP, generate SUCI keys, create folders
	sudo modprobe sctp
	mkdir -p logs captures
	./scripts/gen-hnet-keys.sh

build:      ## build Open5GS + UERANSIM images from pinned tags
	docker compose --profile build build

up:         ## start core network + gNB
	docker compose up -d $(CORE)

provision:  ## insert lab subscribers into the UDR
	./scripts/provision.sh

ue:         ## attach the baseline UE
	docker compose up -d ue

status:     ## health check + ping through the 5G user plane
	./scripts/status.sh

test:       ## end-to-end smoke test (after up + provision)
	./scripts/smoke-test.sh

capture:    ## tcpdump on br-5glab -> captures/$(NAME)-<ts>.pcap (Ctrl+C to stop)
	CAPTURE_NAME=$(NAME) docker compose --profile capture run --rm capture

logs:       ## follow logs of a service: make logs S=amf
	docker compose logs -f $(S)

suci:       ## Scenario 03: UE with SUCI Profile A
	docker compose --profile suci up -d ue-suci

attacks:    ## Scenario 04: rogue + cloned UE
	docker compose --profile attacks up -d ue-rogue ue-wrongkey

ntn:        ## Scenario 06: run the delay sweep
	for d in 0 26 42 158 541; do ./scripts/ntn-delay.sh $$d; done

down:       ## stop everything (keeps subscriber DB)
	docker compose --profile '*' down

clean:      ## stop everything and wipe the DB volume + logs
	docker compose --profile '*' down -v
	rm -f logs/*.log logs/*.txt

help:
	@grep -E '^[a-z]+:.*##' Makefile | sed 's/:.*##/\t/'
