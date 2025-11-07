#!/usr/bin/env node

/*
 * Copyright (c) 2023 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

const path = require('path');
const fs = require('fs');
const { execSync } = require('child_process');

const HVIGOR_WRAPPER_PREF = 'HVIGOR_WRAPPER_';
const HVIGOR_USER_HOME_PAGE = 'HVIGOR_USER_HOME';
const HVIGOR_WRAPPER_SCRIPT_DEFAULT_NAME = 'hvigor-wrapper.js';
const HVIGOR_WRAPPER_SCRIPT_WIN_DEFAULT_NAME = 'hvigor-wrapper.bat';
const HVIGOR_PREF = 'HVIGOR_';
const HVIGOR_PROJECT_DEPENDENCY_UNIQUE_ID = 'projectDependencyUniqueId';

function getCommand() {
    return process.platform === 'win32' ? 'hvigor.bat' : 'hvigor';
}

function executeCommand() {
    const args = process.argv.slice(2);
    const command = getCommand();
    
    try {
        execSync(`${command} ${args.join(' ')}`, { 
            stdio: 'inherit',
            cwd: process.cwd()
        });
    } catch (error) {
        console.error('Error executing hvigor command:', error.message);
        process.exit(1);
    }
}

if (require.main === module) {
    executeCommand();
}