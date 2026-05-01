*** Settings ***
Library             Collections
Resource            ${CURDIR}/../add_user_utilities.resource
Resource            ${CURDIR}/../../shared/api_url.resource

Suite Setup         Initialize Get User Session
Suite Teardown      Delete All Sessions

Test Tags           api    users


*** Variables ***
${SESSION_ALIAS}                        get_user_profile_session
${SUITE_UNIQUE_TAG_PREFIX}              TC-
${HAPPY_PATH_UNIQUE_TAG_PREFIX}         ${SUITE_UNIQUE_TAG_PREFIX}H-
${NEGATIVE_PATH_UNIQUE_TAG_PREFIX}      ${SUITE_UNIQUE_TAG_PREFIX}N-
${EDGE_CASE_UNIQUE_TAG_PREFIX}          ${SUITE_UNIQUE_TAG_PREFIX}E-


*** Test Cases ***
Retrieve Profile With A Valid Token
    [Documentation]    Verify that an authenticated user can successfully retrieve their own profile data.
    [Tags]    ${HAPPY_PATH_UNIQUE_TAG_PREFIX}01    smoke    happy
    ${user} =    Build And Create User
    ...    email=john.doe.1710@invalid.invalid
    ...    password=Password1710!
    ${response} =    Send Get User Profile Request    ${user}
    Reponse Status Should Be 200    ${response}
    Reponse Dictionary Should Be Valid    ${user}    ${response}
    [Teardown]    Delete User    ${user}

Response Returns The Correct Email
    [Documentation]    Verify that the email returned in the response matches the email used at user creation.
    [Tags]    data-integrity    ${HAPPY_PATH_UNIQUE_TAG_PREFIX}02    happy
    ${user} =    Build And Create User    email=jane.smith.1710@invalid.invalid
    ${response} =    Send Get User Profile Request    ${user}
    Reponse Status Should Be 200    ${response}
    Reponse Email Should Be Equal To Request Email    ${response}    ${user}
    [Teardown]    Delete User    ${user}

Response Content-Type is JSON
    [Documentation]    Verify that the response Content-Type header is application/json
    [Tags]    contract    happy    ${HAPPY_PATH_UNIQUE_TAG_PREFIX}03
    ${user} =    Build And Create User    email=mark.test.1710@invalid.invalid
    ${response} =    Send Get User Profile Request    ${user}
    Response Content Type Should Be JSON    ${response}
    [Teardown]    Delete User    ${user}

Request Without Authorization Header
    [Documentation]    Verify that the endpoint rejects requests sent without an Authorization header.
    [Tags]    negative    ${NEGATIVE_PATH_UNIQUE_TAG_PREFIX}01
    ${user} =    Build And Create User    email=playmaker1710@invalid.invalid
    ${reponse} =    Send Get User Profile Request With Custom Headers
    Reponse Status Should Be 401    ${reponse}
    [Teardown]    Delete User    ${user}

Request with an invalid token
    [Documentation]    Verify that the endpoint rejects requests sent with a malformed or invalid token.
    [Tags]    negative    ${NEGATIVE_PATH_UNIQUE_TAG_PREFIX}02
    ${user} =    Build And Create User    email=playmaker1710@invalid.invalid
    ${headers} =    Create Authorization Header    invalid_token_1710
    ${response} =    Send Get User Profile Request With Custom Headers    headers=${headers}
    Reponse Status Should Be 401    ${response}
    [Teardown]    Delete User    ${user}

Request with a revoked token after logout
    [Documentation]    Verify that a token can no longer be used after the user has logged out.
    [Tags]    negative    session    ${NEGATIVE_PATH_UNIQUE_TAG_PREFIX}003
    ${user} =    Build And Create User    email=logout.user.1710@invalid.invalid
    ${token} =    Get User Token    ${user}
    Logout User Using Token    ${token}
    &{headers} =    Create Authorization Header    ${token}
    ${response} =    Send Get User Profile Request With Custom Headers    headers=${headers}
    Reponse Status Should Be 401    ${response}
    [Teardown]    Delete User    ${user}

Authorization header without "Bearer" prefix
    [Documentation]    Verify how the API handles a token sent without the Bearer keyword.
    [Tags]    edge    format    ${EDGE_CASE_UNIQUE_TAG_PREFIX}01
    ${user} =    Build And Create User    email=edge.bearer.1710@invalid.invalid
    ${token} =    Get User Token    ${user}
    &{headers} =    Create Dictionary    Authorization=${token}
    ${response} =    Send Get User Profile Request With Custom Headers    ${headers}
    Reponse Status Should Be 200    ${response}
    [Teardown]    Delete User    ${user}

Wrong HTTP method on /users/me
    [Documentation]    Verify that an unsupported HTTP method on /users/me does not return user data.
    [Tags]    edge    method    ${EDGE_CASE_UNIQUE_TAG_PREFIX}02
    ${user} =    Build And Create User    email=edge.method.1710@invalid.invalid
    ${token} =    Get User Token    ${user}
    ${headers} =    Create Authorization Header    ${token}
    ${response} =    Send Post Request    /users/me    ${headers}
    Reponse Status Should Be 404    ${response}
    [Teardown]    Delete User    ${user}

Request With A Deleted User's Token
    [Documentation]    Verify that a token tied to a deleted user account is no longer accepted.
    [Tags]    edge    lifecycle    ${EDGE_CASE_UNIQUE_TAG_PREFIX}03
    ${user} =    Build And Create User    email=deleted.user.1710@invalid.invalid
    ${token} =    Get User Token    ${user}
    Delete User    ${user}
    ${headers} =    Create Authorization Header    ${token}
    ${reponse} =    Send Get User Profile Request With Custom Headers    ${headers}
    Reponse Status Should Be 401    ${reponse}

*** Keywords ***
Initialize Get User Session
    [Documentation]    ...
    Create Session
    ...    alias=${SESSION_ALIAS}
    ...    url=${GET_USER_PROFILE_URL}
    ...    verify=False

Send Get User Profile Request
    [Documentation]    ...
    [Arguments]    ${user}
    ${token} =    Get User Token    ${user}
    &{headers} =    Create Dictionary    Authorization=Bearer ${token}

    ${response} =    GET On Session
    ...    alias=${SESSION_ALIAS}
    ...    url=${EMPTY}
    ...    headers=&{headers}
    ...    expected_status=any
    RETURN    ${response}

Send Get User Profile Request With Custom Headers
    [Documentation]    ...
    [Arguments]    ${headers}=${EMPTY}
    ${response} =    GET On Session
    ...    alias=${SESSION_ALIAS}
    ...    url=${EMPTY}
    ...    headers=${headers}
    ...    expected_status=any
    RETURN    ${response}

Send Post Request
    [Documentation]    ...
    [Arguments]    ${url}    ${headers}
    ${response} =    POST    url=${url}    headers=${headers}
    RETURN    ${response}

Reponse Status Should Be 200
    [Documentation]    ...
    [Arguments]    ${response}
    Status Should Be    200    ${response}

Reponse Status Should Be 401
    [Documentation]    ...
    [Arguments]    ${response}
    Status Should Be    401    ${response}

Reponse Status Should Be 404
    [Documentation]    ...
    [Arguments]    ${response}
    Status Should Be    404    ${response}

Reponse Dictionary Should Be Valid
    [Documentation]    ...
    [Arguments]    ${request_body}    ${response}
    ${response_body} =    Set Variable    ${response.json()}
    Should Not Be Empty    ${response_body}[_id]
    Should Be Equal As Strings    ${request_body}[firstName]    ${response_body}[firstName]
    Should Be Equal As Strings    ${request_body}[lastName]    ${response_body}[lastName]
    Reponse Email Should Be Equal To Request Email    ${response}    ${request_body}
    Should Be True    ${response_body}[__v]

Build And Create User
    [Documentation]    ...
    [Arguments]    ${email}    ${password}=${EMPTY}
    ${user} =    Build User    email=${email}    password=${password}
    Create User    ${user}
    RETURN    ${user}

Build User
    [Documentation]    ...
    [Arguments]    ${firstName}=John
    ...    ${lastName}=Doe
    ...    ${email}=john.doe.1710@invalid.invalid
    ...    ${password}=${None}
    ${is_empty} =    Evaluate    not $password
    ${password} =    Set Variable If    ${is_empty}    Str0ngP@ssword1710
    &{user} =    Create Dictionary
    ...    firstName=${firstName}
    ...    lastName=${lastName}
    ...    email=${email}
    ...    password=${password}
    RETURN    &{user}

Reponse Email Should Be Equal To Request Email
    [Documentation]    ...
    [Arguments]    ${response}    ${request_body}
    Should Be Equal As Strings    ${request_body}[email]    ${response.json()}[email]

Response Content Type Should Be JSON
    [Documentation]    ...
    [Arguments]    ${response}
    Should Be Equal As Strings    ${response.headers}[content-type]    application/json; charset=utf-8

Logout User Using Token
    [Documentation]    ...
    [Arguments]    ${token}
    ${headers} =    Create Authorization Header    ${token}
    POST
    ...    url=${LOGOUT_URL}
    ...    headers=${headers}
    ...    verify=${False}
    ...    expected_status=200

Create Authorization Header
    [Documentation]    ...
    [Arguments]    ${token}
    ${header} =    Create Dictionary    Authorization=Bearer ${token}
    RETURN    ${header}
