*** Settings ***
Library     RequestsLibrary
Resource    ${CURDIR}/../config/env.resource
Resource    ${CURDIR}/../shared/api_url.resource


*** Keywords ***
Get User Token
    [Documentation]    ...
    [Arguments]    ${user}
    ${response} =    POST
    ...    url=${LOGIN_URL}
    ...    json=${user}
    ...    verify=${False}
    RETURN    ${response.json()}[token]

Delete User
    [Documentation]    ...
    [Arguments]    ${user}
    ${token} =    Get User Token    ${user}
    ${headers} =    Create Dictionary    Authorization=Bearer ${token}
    DELETE
    ...    url=${DELETE_USER_URL}
    ...    headers=${headers}
    ...    verify=${False}

Create User
    [Documentation]    ...
    [Arguments]    ${user}
    POST
    ...    url=${ADD_USER_URL}
    ...    json=${user}
    ...    verify=${False}
