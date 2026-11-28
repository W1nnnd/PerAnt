// SPDX-License-Identifier: MIT
import 'workspace_state.dart';
import 'persistence_native.dart' as platform;

Future<WorkspacePersistence> openWorkspacePersistence() =>
    platform.openPersistence();
