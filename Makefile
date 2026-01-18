# Optionally include .env file
-include .env

.IMAGES := `docker images --filter "dangling=true" -q --no-trunc`
.EXECUTABLE_NAME := rcon
.DEFAULT_GOAL := nothing

### CLI make options ###

# build go executable to root directory
build:
	go build -o ./${.EXECUTABLE_NAME} ./cmd/gorcon

# need clean to remove both executable, and build directory if present
# with presence of build directory, `make build` thinks build is already complete
clean:
	rm -rf ./build/
	rm -rf rcon

### ---------- ###

### Docker make options ###

docker-clean:
	docker rmi ${.IMAGES} 2> /dev/null ||:

docker-build:
	docker build -f Dockerfile \
      --build-arg VERSION="${VERSION}" \
      -t outdead/rcon .

	docker rmi ${.IMAGES} 2> /dev/null ||:

# example: make docker-run args="-e {environment_name}" command=players
docker-run:
	docker run -it --rm \
      -v $(CURDIR)/rcon-local.yaml:/rcon.yaml \
      outdead/rcon ./rcon -c /rcon.yaml ${args} $(command)

### ---------- ###

### Compile / Release options ###

# If the first argument is "docker-deploy"...
ifeq (compile, $(firstword $(MAKECMDGOALS)))
  # use the rest as arguments for "run"
  RUN_ARGS := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
  # ...and turn them into do-nothing targets
  $(eval $(RUN_ARGS):;@:)
endif

compile:
	sh scripts/local/compile.sh $(RUN_ARGS)

run:
	sh scripts/local/run.sh

lint:
	golangci-lint run

### ---------- ###

nothing:
	@echo "nothing to do"
