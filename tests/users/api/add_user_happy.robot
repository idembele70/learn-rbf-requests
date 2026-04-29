*** Settings ***
Library             Collections
Library             RequestsLibrary
Library             JSONLibrary
Resource            ${CURDIR}/../../shared/api_url.resource
Resource            ${CURDIR}/../add_user_utilities.resource

Suite Setup         Initialize Add User Happy Path Session
Suite Teardown      Delete All Sessions

Test Tags           api    users    happy_path    regression


*** Variables ***
${SESSION_ALIAS}        add_user_happy_path_session
${PATH_BASE_URL}        /users
${PAYLOAD_FILE_PATH}    tests/users/data/add_user_happy_path_data.json
${CASE_ID_PREFIX}       TC_ADD_USER_


*** Test Cases ***
Create User With All Valid Fields
    [Documentation]    Verify a new user can be created with all valid required fields.
    [Tags]    smoke    ${CASE_ID_PREFIX}001
    ${user} =    Get User    ${CASE_ID_PREFIX}001
    ${response} =    Send Create User Request    ${user}
    Validate Create User Request    ${response}    ${user}
    [Teardown]    Delete User    ${user}

Create User With minimum valid password length (7 characters)
    [Documentation]    ...
    [Tags]    edge_case    ${CASE_ID_PREFIX}002
    ${user} =    Get User    ${CASE_ID_PREFIX}002
    ${response} =    Send Create User Request    ${user}

    Status Should Be    201    ${response}

    ${body} =    Set Variable    ${response.json()}
    Should Not Be Empty    ${body}[token]
    Should Not Be Empty    ${body}[user][_id]

    [Teardown]    Delete User    ${user}

Create User With Email Containing Valid Special Characters
    [Documentation]    Verify the API accepts emails with valid special characters allowed by RFC 5322 (., +, -, _).
    [Tags]    ${CASE_ID_PREFIX}003
    ${user} =    Get User    ${CASE_ID_PREFIX}003
    ${response} =    Send Create User Request    ${user}
    Status Should Be    201    ${response}

    ${email} =    Evaluate    $response.json()['user']['email']
    Should Be Equal    ${email}    ${user}[email]

    [Teardown]    Delete User    ${user}


*** Keywords ***
Initialize Add User Happy Path Session
    [Documentation]    ...
    Create Session
    ...    alias=${SESSION_ALIAS}
    ...    url=${API_BASE_URL}
    ...    verify=${False}

Send Create User Request
    [Documentation]    ...
    [Arguments]    ${payload}
    ${response} =    POST On Session
    ...    alias=${SESSION_ALIAS}
    ...    url=${PATH_BASE_URL}
    ...    expected_status=any
    ...    json=${payload}
    RETURN    ${response}

Validate Create User Request
    [Documentation]    ...
    [Arguments]    ${response}    ${expected_payload}
    Status Should Be    expected_status=201    response=${response}
    ${body} =    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${body}    user
    Dictionary Should Contain Key    ${body}    token

    ${user} =    Set Variable    ${body}[user]
    Dictionary Should Contain Key    ${user}    _id
    Dictionary Should Contain Key    ${user}    firstName
    Dictionary Should Contain Key    ${user}    lastName
    Dictionary Should Contain Key    ${user}    email
    Should Be Equal As Strings    ${user}[firstName]    ${expected_payload}[firstName]
    Should Be Equal As Strings    ${user}[lastName]    ${expected_payload}[lastName]
    Should Be Equal As Strings    ${user}[email]    ${expected_payload}[email]

    Should Not Be Empty    ${body}[token]

Load Users
    [Documentation]    ...
    ${json} =    Load Json From File    ${PAYLOAD_FILE_PATH}
    RETURN    ${json}

Get User
    [Documentation]    ...
    [Arguments]    ${case_id}
    ${users} =    Load Users
    ${user} =    Get From Dictionary    ${users}    ${case_id}
    RETURN    ${user}
