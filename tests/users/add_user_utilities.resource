*** Settings ***
Library     Collections
Library     RequestsLibrary
Library     JSONLibrary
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

Load Users
    [Documentation]    ...
    [Arguments]    ${file_path}
    ${users} =    Load Json From File    ${file_path}
    RETURN    ${users}

Send Add User Request
    [Documentation]    ...
    [Arguments]    ${user}    ${session_alias}
    ${response} =    POST On Session
    ...    alias=${session_alias}
    ...    url=${EMPTY}
    ...    json=${user}
    ...    expected_status=any
    RETURN    ${response}

Find User With Case ID In Dictionary
    [Documentation]    ...
    [Arguments]    ${users}    ${case_id_prefix}
    ${case_id} =    Get Test Case Unique ID    ${case_id_prefix}
    ${matches} =    Get Value From Json    ${users}    $..['${case_id}']
    ${user} =    Get From List    ${matches}    0
    RETURN    ${user}

Get Test Case Unique ID
    [Documentation]    ...
    [Arguments]    ${case_id_prefix}
    ${index} =    Set Variable    0
    FOR    ${tag}    IN    @{TEST_TAGS}
        IF    '${tag}'.startswith('${case_id_prefix}')    BREAK
        ${index} =    Evaluate    ${index} + 1
    END

    ${case_id} =    Get From List    ${TEST_TAGS}    ${index}
    RETURN    ${case_id}
