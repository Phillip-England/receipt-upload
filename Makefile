.PHONY: install sync run worker check clean

DEV_CONFIG := runtime/dev.env

install:
	go install .

sync:
	go mod download

run:
	@test -f $(DEV_CONFIG) || go run . config init --path $(DEV_CONFIG)
	ADMIN_USERNAME=admin ADMIN_PASSWORD=secret go run . serve --config $(DEV_CONFIG) --host 127.0.0.1 --port 8725

worker:
	@test -f $(DEV_CONFIG) || go run . config init --path $(DEV_CONFIG)
	ADMIN_USERNAME=admin ADMIN_PASSWORD=secret go run . worker --config $(DEV_CONFIG)

check:
	gofmt -w *.go
	go test ./...

clean:
	rm -rf receipt-upload

docker:
	docker build -t receipt-upload . && docker run --rm \
	       	-p 8725:8725 \
		-v $(CURDIR)/config:/app/config \
		-v $(CURDIR)/data:/app/data \
	       	receipt-upload 
