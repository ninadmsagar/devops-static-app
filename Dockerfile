
# Use the official Nginx image as the base image
FROM nginx:alpine

# Remove the default Nginx index page
RUN rm -f /usr/share/nginx/html/index.html

# Copy our application into the Nginx web root
COPY index.html /usr/share/nginx/html/index.html

# Document the port used by Nginx
EXPOSE 80

# Run Nginx in the foreground
CMD ["nginx", "-g", "daemon off;"]
