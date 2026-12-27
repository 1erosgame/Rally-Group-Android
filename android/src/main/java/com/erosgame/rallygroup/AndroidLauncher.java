package com.erosgame.rallygroup;

import android.app.AlertDialog;
import android.os.Bundle;
import android.util.Log;
import com.badlogic.gdx.backends.android.AndroidApplication;
import com.badlogic.gdx.backends.android.AndroidApplicationConfiguration;

public class AndroidLauncher extends AndroidApplication {
    private static final String PREFS = "rally_diagnostics";
    private static final String LAST_CRASH = "last_java_crash";

    private void saveCrash(String label, Throwable error) {
        StringBuilder details = new StringBuilder(label).append("\n");
        details.append(error.getClass().getName()).append(": ")
                .append(String.valueOf(error.getMessage())).append("\n");
        for (StackTraceElement item : error.getStackTrace()) {
            details.append("at ").append(item.toString()).append("\n");
        }
        getSharedPreferences(PREFS, MODE_PRIVATE).edit()
                .putString(LAST_CRASH, details.toString()).commit();
        Log.e("RALLY_GROUP_CRASH", details.toString(), error);
    }

    private void showPreviousCrash(String details) {
        new AlertDialog.Builder(this)
                .setTitle("RALLY GROUP - diagnóstico")
                .setMessage("Se detectó un error Java en la apertura anterior.\n\n"
                        + details
                        + "\nEste informe se conserva para identificar el fallo.")
                .setCancelable(false)
                .setPositiveButton("Intentar iniciar", (dialog, which) -> {
                    getSharedPreferences(PREFS, MODE_PRIVATE).edit()
                            .remove(LAST_CRASH).apply();
                    startGame();
                })
                .setNegativeButton("Cerrar", (dialog, which) -> finish())
                .show();
    }

    private void startGame() {
        try {
            AndroidApplicationConfiguration config = new AndroidApplicationConfiguration();
            config.useAccelerometer = false;
            config.useCompass = false;
            config.useWakelock = true;
            config.numSamples = 0;
            initialize(new RallyGame(), config);
        } catch (Throwable error) {
            saveCrash("Fallo durante initialize()", error);
            new AlertDialog.Builder(this)
                    .setTitle("No se pudo iniciar RALLY GROUP")
                    .setMessage(error.toString())
                    .setPositiveButton("Cerrar", (dialog, which) -> finish())
                    .show();
        }
    }

    @Override public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        final Thread.UncaughtExceptionHandler previous =
                Thread.getDefaultUncaughtExceptionHandler();
        Thread.setDefaultUncaughtExceptionHandler((thread, error) -> {
            saveCrash("Hilo: " + thread.getName(), error);
            if (previous != null) {
                previous.uncaughtException(thread, error);
            } else {
                android.os.Process.killProcess(android.os.Process.myPid());
                System.exit(10);
            }
        });

        String oldCrash = getSharedPreferences(PREFS, MODE_PRIVATE)
                .getString(LAST_CRASH, null);
        if (oldCrash != null) {
            showPreviousCrash(oldCrash);
        } else {
            startGame();
        }
    }
}
