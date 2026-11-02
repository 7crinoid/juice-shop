# Image of the reference application (OWASP Juice Shop), built from app/.
# Deliberately naive: it works, but nothing is hardened yet (TP4).
FROM node:24

# Skip the Cypress binary: end-to-end tests are not run in this image
ENV CYPRESS_INSTALL_BINARY=0

COPY . /juice-shop
WORKDIR /juice-shop/app
RUN npm install

EXPOSE 3000
CMD ["npm", "start"]
