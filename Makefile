build-GinFunction:
	GOOS=linux GOARCH=arm64 go build -o $(ARTIFACTS_DIR)/main ./cmd/local/main.go
	cp run.sh $(ARTIFACTS_DIR)/run.sh
	chmod +x $(ARTIFACTS_DIR)/run.sh
