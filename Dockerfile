# Stage 1: The Builder Environment
FROM ruby:3.2.2 AS builder

# Set the working directory inside the container
WORKDIR /usr/src/app

# Install dependencies required to build the site
# Try Alpine's apk first; fall back to Debian's apt-get if apk isn't available.
RUN set -eux; \
	if command -v apk >/dev/null 2>&1; then \
		apk add --no-cache build-base; \
	elif command -v apt-get >/dev/null 2>&1; then \
		apt-get update && apt-get install -y build-essential; \
	else \
		echo 'No supported package manager found (apk or apt-get)'; exit 1; \
	fi

# Copy the Gemfile and Gemfile.lock to leverage Docker's layer caching
COPY Gemfile Gemfile.lock ./

# Install the Ruby gems
RUN bundle install

# Copy the rest of the application source code
COPY . .

# Build the Jekyll site. The output will be in the /usr/src/app/_site directory.
RUN bundle exec jekyll build

# ---

# Stage 2: The Production Environment
# We use a lightweight Nginx image to serve the static files.
FROM nginx:alpine

# Copy the built static site from the 'builder' stage
COPY --from=builder /usr/src/app/_site /usr/share/nginx/html

# Expose port 80 to allow traffic to the web server
EXPOSE 80
