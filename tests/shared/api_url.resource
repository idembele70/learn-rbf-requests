*** Settings ***
Resource    ${CURDIR}/../config/env.resource


*** Variables ***
# Users Endpoint
${USERS_ENDPOINT_BASE_PATH}     /users
${ADD_USER_URL}                 ${API_BASE_URL}${USERS_ENDPOINT_BASE_PATH}
${LOGIN_URL}                    ${API_BASE_URL}${USERS_ENDPOINT_BASE_PATH}/login
${DELETE_USER_URL}              ${API_BASE_URL}${USERS_ENDPOINT_BASE_PATH}/me
